# deel_scraper_account

{% docs deel_scraper_account__account_priority %}
Priority based on urgency to scrape the account:
0 - Prospect requested a demo
1 - Prospect deemed Marketing Qualified
2 - The account has an open opportunity
3 - Existing customer account
4 - The account is owned by a user in Sales (Sales Role is not null)
5 - Everybody else - don't need to be scraped
{% enddocs %}

{% docs deel_scraper_account__has_fresh_data_cognism %}
The account has been scraped by Cognism within the last 90 days
{% enddocs %}

{% docs deel_scraper_account__has_fresh_data_linkedin %}
The account has been scraped by our LinkedIn scraper within the last 90 days
{% enddocs %}
