{% docs deel_marketing_int_salesforce_prospects__prospect_id %}
Hash of contact_id and lead_id, representing an individual who has connected with our marketing content in some way
{% enddocs %}

{% docs deel_marketing_int_salesforce_prospects__prospect_created_at %}
The time a prospect was created, whichever one is earlier of the created_at timestamps on the associated lead/contact
{% enddocs %}

{% docs deel_marketing_sales_prospects__marketing_qualified_at %}
The time the prospect was confirmed as marketing qualified (typically defined by a form-fill or other conversion
on Salesforce)
{% enddocs %}

{% docs salesforce_accounts__is_demandbase_paid_abm_account %}
Boolean (true/false) field, indicating whether an account is being targeted through account based marketing by paid marketing team (Demandbase)
{% enddocs %}

{% docs salesforce_accounts__is_demandbase_lifecycle_abm_account %}
Boolean (true/false) field, indicating whether an account is being targeted through account based marketing by lifecycle marketing team (Demandbase)
{% enddocs %}

{% docs deel_marketing_sales_prospects__products_of_interest %}
Product(s) that the prospect has shown interest in via demo form
{% enddocs %}