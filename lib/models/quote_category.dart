enum QuoteCategory {
  goodMorning('सुप्रभात', 'Good Morning'),
  motivational('प्रेरणादायक', 'Motivational'),
  shayari('शायरी', 'Shayari'),
  religious('धार्मिक', 'Religious'),
  love('प्रेम', 'Love'),
  festival('त्योहार', 'Festival');

  final String hindiLabel;
  final String englishLabel;

  const QuoteCategory(this.hindiLabel, this.englishLabel);
}
