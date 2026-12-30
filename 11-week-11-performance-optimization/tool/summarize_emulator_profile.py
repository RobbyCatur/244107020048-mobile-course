"""Summarize recorded Flutter.Frame events and plot the original VM timeline."""

from collections import defaultdict
import json
from pathlib import Path
import statistics

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt


ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'docs/evidence/profile'
SCREENSHOTS = ROOT / 'screenshots'
SCREENSHOTS.mkdir(exist_ok=True)
summary = {}
chart_limit_ms = max(
    max(frame['build'], frame['raster']) / 1000
    for label in ('before', 'after')
    for frame in json.loads((DATA / f'{label}-frames.json').read_text(encoding='utf-8'))
) * 1.05

for label in ('before', 'after'):
    trace = json.loads((DATA / f'{label}-timeline.json').read_text(encoding='utf-8'))
    events = trace['traceEvents']
    starts = defaultdict(list)
    spans = []
    for event in events:
        phase = event.get('ph')
        key = (event.get('name'), event.get('tid'),
               event.get('id') if phase in ('b', 'e') else None)
        if phase in ('B', 'b'):
            starts[key].append(event)
        elif phase in ('E', 'e') and starts[key]:
            start = starts[key].pop()
            spans.append((start, event['ts'] - start['ts']))

    frames = json.loads((DATA / f'{label}-frames.json').read_text(encoding='utf-8'))
    assert frames, 'No Flutter.Frame events were recorded'
    origin = trace['timeOriginMicros']
    end = origin + trace['timeExtentMicros']
    frames = [f for f in frames if origin <= f['startTime'] <= end]
    assert frames, 'Frame timestamps fall outside the recorded scenario'
    ui = [f['build'] / 1000 for f in frames]
    raster = [f['raster'] / 1000 for f in frames]
    before_memory = json.loads((DATA / f'{label}-memory-before.json').read_text())
    after_memory = json.loads((DATA / f'{label}-memory-after.json').read_text())
    summary[label] = dict(
        frames=len(frames), ui_mean_ms=statistics.mean(ui),
        raster_mean_ms=statistics.mean(raster),
        slow_ui=sum(t > 1000 / 60 for t in ui),
        slow_raster=sum(t > 1000 / 60 for t in raster),
        slow_either=sum(max(f['build'], f['raster']) > 1_000_000 / 60 for f in frames),
        heap_before_bytes=before_memory['heapUsage'],
        heap_after_bytes=after_memory['heapUsage'],
        external_before_bytes=before_memory['externalUsage'],
        external_after_bytes=after_memory['externalUsage'],
    )

    fig, axes = plt.subplots(2, 1, figsize=(13, 7), layout='constrained')
    axes[0].plot(ui, label='UI build', color='#2563eb', linewidth=1)
    axes[0].plot(raster, label='Raster', color='#e4572e', linewidth=1)
    axes[0].axhline(1000 / 60, color='#555555', linestyle='--', label='Budget 60 Hz')
    axes[0].set(xlabel='Recorded frame', ylabel='Milliseconds',
                title=f'Flutter profile / 10inch / {label}: original FrameTiming events')
    axes[0].legend(loc='upper right')
    axes[0].set_ylim(0, chart_limit_ms)
    axes[0].grid(alpha=0.2)

    # Use the most expensive captured UI frame, with actual nested event spans.
    worst = max(frames, key=lambda f: f['build'])
    start = worst['startTime']
    finish = start + worst['build']
    candidates = [(e, duration) for e, duration in spans
                  if e.get('cat') == 'Dart' and e.get('ph') == 'B'
                  and e['ts'] < finish and e['ts'] + duration > start]
    candidates.sort(key=lambda item: (item[0]['ts'], -item[1]))
    levels = []
    for event, duration in candidates:
        left = max(start, event['ts'])
        right = min(finish, event['ts'] + duration)
        level = next((i for i, used in enumerate(levels) if used <= left), len(levels))
        if level == len(levels):
            levels.append(right)
        else:
            levels[level] = right
        axes[1].broken_barh([((left - start) / 1000, (right - left) / 1000)],
                            (level, 0.8), facecolors=plt.cm.tab20(level % 20))
        if (right - left) > worst['build'] * 0.07:
            axes[1].text((left - start) / 1000, level + 0.4, event['name'],
                         fontsize=7, va='center', clip_on=True)
    axes[1].set(xlabel='Milliseconds within selected UI frame', ylabel='Nested spans',
                title=f'VM timeline: frame {worst["number"]}, UI {worst["build"] / 1000:.2f} ms')
    axes[1].set_ylim(max(1, len(levels)), -0.3)
    axes[1].set_xlim(0, worst['build'] / 1000)
    fig.savefig(SCREENSHOTS / f'{label}-timeline.png', dpi=140)
    plt.close(fig)

(DATA / 'summary.json').write_text(json.dumps(summary, indent=2), encoding='utf-8')
print(json.dumps(summary, indent=2))
