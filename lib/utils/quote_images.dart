import '../models/quote_category.dart';

class QuoteImages {
  static const List<String> quoteTemplates = [
    'assets/images/templates/Quote JPEGS/1.jpg',
    'assets/images/templates/Quote JPEGS/2.jpg',
    'assets/images/templates/Quote JPEGS/3.jpg',
    'assets/images/templates/Quote JPEGS/4.jpg',
    'assets/images/templates/Quote JPEGS/5.jpg',
    'assets/images/templates/Quote JPEGS/6.jpg',
    'assets/images/templates/Quote JPEGS/7.jpg',
    'assets/images/templates/Quote JPEGS/8.jpg',
    'assets/images/templates/Quote JPEGS/9.jpg',
    'assets/images/templates/Quote JPEGS/10.jpg',
    'assets/images/templates/Quote JPEGS/11.jpg',
    'assets/images/templates/Quote JPEGS/12.jpg',
    'assets/images/templates/Quote JPEGS/13.jpg',
    'assets/images/templates/Quote JPEGS/14.jpg',
    'assets/images/templates/Quote JPEGS/15.jpg',
    'assets/images/templates/Quote JPEGS/16.jpg',
    'assets/images/templates/Quote JPEGS/17.jpg',
    'assets/images/templates/Quote JPEGS/18.jpg',
    'assets/images/templates/Quote JPEGS/19.jpg',
    'assets/images/templates/Quote JPEGS/20.jpg',
  ];
  static List<int> getQuoteIndicesForCategory(QuoteCategory category) {
    switch (category) {
      case QuoteCategory.goodMorning:
        return [0, 1, 2, 3];
      case QuoteCategory.motivational:
        return [4, 5, 6, 7];
      case QuoteCategory.shayari:
        return [8, 9, 10];
      case QuoteCategory.religious:
        return [11, 12, 13];
      case QuoteCategory.love:
        return [14, 15, 16];
      case QuoteCategory.festival:
        return [17, 18, 19];
    }
  }

  static String getQuoteByIndex(int index) {
    return quoteTemplates[index % quoteTemplates.length];
  }

  static String getQuoteForCategory(
    QuoteCategory category,
    int indexInCategory,
  ) {
    final indices = getQuoteIndicesForCategory(category);
    final actualIndex = indices[indexInCategory % indices.length];
    return quoteTemplates[actualIndex];
  }

  static int getQuoteCountForCategory(QuoteCategory category) {
    return getQuoteIndicesForCategory(category).length;
  }
}
