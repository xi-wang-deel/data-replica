# int_salesforce_opportunity_qualifying_source_category

{% docs int_salesforce_opportunity_qualifying_source_category__qualifying_source_category_gtm %}
Identifies the primary source category qualifying the opportunity, such as Marketing Influenced or Partner Influenced.
Used to measure the effectiveness of each source type.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__marketing_qualified_date_at_sqo %}
The most recent date the main POC was marked as Marketing Qualified (MQL) at the time the opportunity qualified (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__marketing_qualified_reason_at_sqo %}
The specific reason the main POC received Marketing Qualified (MQL) status at the time the opportunity qualified (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_sdr_meaningful_connection %}
Indicates if the opportunity had a meaningful SDR interaction within 60 days prior to creation.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_meeting_booked_at_sqo %}
Indicates if the main POC had a scheduled meeting at the time the opportunity qualified (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_opportunity_sdr_owner_id_at_sqo %}
Indicates if the opportunity had an SDR owner assigned at the time of qualification (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_account_csm_manager_at_sqo %}
Indicates if the account had an assigned Customer Success Manager (CSM) at the time of qualification (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_marketing_qualified_to_sqo_within_90d %}
Indicates if the contact progressed from Marketing Qualified (MQL) to Sales Qualified (SQO) status within 90 days.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_srl_reason_null_or_pql_or_over_90d %}
Flags opportunities where the Marketing Qualified (MQL) reason is either NULL or marked as Product Qualified (PQL), or conversion to Sales Qualified (SQO) exceeds 90 days.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__opportunity_created_by_role_group %}
Identifies the role group of the user who created the opportunity.
{% enddocs %}
