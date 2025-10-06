# cognism_account

{% docs cognism_account_account_website_domain %}
If 'www.' is in account_website on Salesforce, the part of the URL after 'www.', otherwise the full account_website 
{% enddocs %}

{% docs cognism_account_is_valid_website %}
Validate if the website matches the account name. This will allow the prevention of bad matches from cognism. 
{% enddocs %}

{% docs cognism_account_is_valid_website_domain %}
Validate if the website domain matches the account name. This will allow the prevention of bad matches from cognism. 
{% enddocs %}

{% docs cognism_account_valid_website %}
If the website is not valid, returns null, so that we dont send the information for Cognism to match. 
{% enddocs %}

{% docs cognism_account_valid_website_domain %}
If the website domain is not valid, returns null, so that we dont send the information for Cognism to match. 
{% enddocs %}