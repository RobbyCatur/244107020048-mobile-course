bool isPublicStudyQuestion(String value) {
  final text = value.trim();
  if (text.isEmpty || text.length > 1000) return false;
  return !RegExp(
    r'([\w.+-]+@[\w.-]+\.[a-zA-Z]{2,})|\b\d{10,16}\b|\bBearer\s+\S+',
    caseSensitive: false,
  ).hasMatch(text);
}
