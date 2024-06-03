{% docs int_account_sales_marketing_monthly__unique_key %}
This is a unique md5 hash on month, account_id, organization_id, primary_product
{% enddocs %}

{% docs int_account_sales_marketing_monthly__activity_month %}
Anchor date for the metric in question (e.g. Sales Qualified Date for Sales Qualified Opportunities)
{% enddocs %}

{% docs int_account_sales_marketing_monthly__accounts_marketing_qualified %}
Number of Marketing Qualified accounts
{% enddocs %}

{% docs int_account_sales_marketing_monthly__opportunities_new_business_sales_qualified %}
Number of New Business opportunities that has been Sales Qualified by our sales team. New Business is based on the opportunity 
type in Salesforce
{% enddocs %}

{% docs int_account_sales_marketing_monthly__opportunities_upsell_sales_qualified %}
Number of Upsell opportunities that has been Sales Qualified by our sales team. Upsell in this context means that the account 
has had a previous Closed Won opportunity for the same primary product
{% enddocs %}

{% docs int_account_sales_marketing_monthly__opportunities_cross_sell_sales_qualified %}
Number of Cross-sell opportunities that has been Sales Qualified by our sales team. Cross-sell in this context refers to 
a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product
{% enddocs %}

{% docs int_account_sales_marketing_monthly__mrr_new_business %}
ARR for New Business opportunities that has been Sales Qualified by our sales team. New Business is based on the opportunity 
type in Salesforce
{% enddocs %}

{% docs int_account_sales_marketing_monthly__mrr_upsell %}
ARR for Upsell opportunities that has been Sales Qualified by our sales team. Upsell in this context means that the account 
has had a previous Closed Won opportunity for the same primary product
{% enddocs %}

{% docs int_account_sales_marketing_monthly__mrr_cross_sell %}
ARR for Cross-sell opportunities that has been Sales Qualified by our sales team. Cross-sell in this context refers to 
a new opportunity for an existing account that has not had a previous Closed Won opportunity for the same primary product
{% enddocs %}
