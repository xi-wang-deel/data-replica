# int_salesforce_opportunity_qualifying_source_category

{% docs int_salesforce_opportunity_qualifying_source_category__qualifying_source_category_gtm %}
Stamp by Snowflake, identifies the primary source category qualifying the opportunity, such as Marketing Influenced or Partner Influenced.
Used to measure the effectiveness of each source type.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__horseman_gtm %}
Stamp by Snowflake, identifies the team responsible for qualifying the opportunity, such as Marketing or SDR
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__qualifying_source_category_src %}
Stamp by Salesforce, identifies the primary source category qualifying the opportunity, such as Marketing Influenced or Partner Influenced.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__horseman_src %}
The source of the opportunity, such as Marketing or SDR.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__qualifying_source_category %}
SSOT to identify the primary source category qualifying the opportunity.
Combines legacy Salesforce values and new Snowflake values to provide a unified view.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__horseman %}
SSOT to identify the team responsible for qualifying the opportunity.
Combines legacy Salesforce values and new Snowflake values to provide a unified view.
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

{% docs int_salesforce_opportunity_qualifying_source_category__has_opportunity_sdr_owner_id_at_sqo %}
Indicates if the opportunity had an SDR owner assigned at the time of qualification (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_account_csm_manager_at_sqo %}
Indicates if the account had an assigned Customer Success Manager (CSM) at the time of qualification (SQO).
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_mql_to_sqo_within_90d %}
Indicates if the contact progressed from Marketing Qualified (MQL) to Sales Qualified (SQO) status within 90 days.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__has_other_mql_reason %}
Flags opportunities where the Marketing Qualified (MQL) reason is NOT NULL, Demo, PQL, WhatsApp Direct Website, Free Account Sign Up or Activated Product Sign Up.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__opportunity_created_by_role_group %}
Identifies the role group of the user who created the opportunity.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__last_sdr_meaningfull_activity_date %}
The most recent timestamp of the SDR had a meaningful activity, if any.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__last_reattribution_case_created_at %}
The most recent timestamp of the manual reattribution case, if any.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__last_qsc_reattribution_case %}
The type of last qualifying source category reattribution case, if any.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__opportunity_name %}
The name of the opportunity.
{% enddocs %}

{% docs int_salesforce_opportunity_qualifying_source_category__opportunity_created_by_id %}
The ID of the user who created the opportunity.
{% enddocs %}
