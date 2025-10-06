# int_client_intelligence_account

{% docs int_client_intelligence_account__last_activity_id_gwc_sdr %}
ID of the last activity (call, meeting, email) a contact of the account had with a GWC SDR
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_ae %}
ID of the last activity (call, meeting, email) a contact of the account had with an AE
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_gwc %}
ID of the last activity (call, meeting, email) a contact of the account had with a GWC
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_id_sdr %}
ID of the last activity (call, meeting, email) a contact of the account had with an SDR
{% enddocs %}

{% docs int_client_intelligence_account__access_email_list %}
A concatenated list with email addresses of all users in the managerial chain of any team member listed on the account. This
can be used to control account level access in reporting tools
{% enddocs %}

{% docs int_client_intelligence_account__account_type %}
'prospect' - if the account has never had any SaaS revenue
'customer' - if the account has had SaaS revenue in the last 6 months
'churned' - if the account has had SaaS revenue before, but none in the last 6 months
{% enddocs %}

{% docs int_client_intelligence_account__last_revenue_date %}
The last date when the account had SaaS revenue
{% enddocs %}

{% docs int_client_intelligence_account__overdue_amount_usd %}
Total Amount USD of Prepaid Billing Invoices overdue
{% enddocs %}

{% docs int_client_intelligence_account__pbc_balance %}
Current balance of Deel Billing Credits
{% enddocs %}

{% docs int_client_intelligence_account__pending_not_overdue_usd %}
Prepaid Billing Invoices not yet due
{% enddocs %}

{% docs int_client_intelligence_account__last_call_link %} 
Gong Link to latest call
{% enddocs %}

{% docs int_client_intelligence_account__last_call_date %} 
Last call date for the organization registered in Gong
{% enddocs %}

{% docs int_client_intelligence_account__last_call_participants %}
Last call participant list for the organization registered in Gong
{% enddocs %}

{% docs int_client_intelligence_account__last_call_spotlight_brief %}
Last call summary for the organization registered in Gong
{% enddocs %}

{% docs int_client_intelligence_account__last_call_spotlight_next_steps %}
Last call next steps for the organization registered in Gong
{% enddocs %}

{% docs int_client_intelligence_account__total_escalations %}
Total number of escalations 
{% enddocs %}

{% docs int_client_intelligence_account__open_escalations %} 
Number of current open escalations 
{% enddocs %}

{% docs int_client_intelligence_account__closed_escalations %} 
Number of closed escalations 
{% enddocs %}

{% docs int_client_intelligence_account__account_owner_name %} 
Name of the owner of the account in Salesforce
{% enddocs %}

{% docs int_client_intelligence_account__csm_name %} 
Name of the CSM assigned to the account in Salesforce
{% enddocs %}

{% docs int_client_intelligence_account__annual_revenue_enriched %}
The annual revenue from the company
{% enddocs %}

{% docs int_client_intelligence_account__year_founded_enriched %}
The year in which the company was founded
{% enddocs %}

{% docs int_client_intelligence_account__total_funding_amount_enriched %}
The total amount that was funded to the company.
{% enddocs %}

{% docs int_client_intelligence_account__latest_funding_amount_enriched %}
The last value that was funded to the company
{% enddocs %}

{% docs int_client_intelligence_account__latest_funding_date_enriched %}
The date of the last funding
{% enddocs %}

{% docs int_client_intelligence_account__number_of_locations_enriched %}
Number of countries the company is present
{% enddocs %}

{% docs int_client_intelligence_account__latest_funding_round_enriched %}
The last type of funding
{% enddocs %}

{% docs int_client_intelligence_account__ownership_type_enriched %}
The type of owernship Private or Public
{% enddocs %}

{% docs int_client_intelligence_account__employee_growth_1_year_enriched %}
Percent of growth of number of employees in 1 year time
{% enddocs %}

{% docs int_client_intelligence_account__employee_growth_2_year_enriched %}
Percent of growth of number of employees in 2 years time
{% enddocs %}

{% docs int_client_intelligence_account__total_zendesk_tickets_opened %}
Total number of zendesk tickets opened by this organization.
{% enddocs %}

{% docs int_client_intelligence_account__last_zendesk_ticket_created_at %}
Timestamp of the last zendesk ticket created by this organization.
{% enddocs %}

{% docs int_client_intelligence_account__last_scaled_pool_zendesk_ticket_created_at %}
Timestamp of the last zendesk ticket created by this organization being in scaled pool segment.
{% enddocs %}

{% docs int_client_intelligence_account__last_cs_activity_date %}
Date of last activity registered in cs.
{% enddocs %}

{% docs int_client_intelligence_account__last_non_email_cs_activity_date %}
Date of last activity registered in cs that was not an email acitivity.
{% enddocs %}

{% docs int_organization_engagement_daily__last_meeting_cs_activity_date %}
Date of the last engagement qualifying activity recorded in Gainsight, before the reporting date. Engagement qualifying activity type 'Meeting'.
{% enddocs %}

{% docs int_organization_engagement_daily__last_high_engagement_cs_activity_date %}
Date of the last high engagement qualifying activity recorded in Gainsight, before the reporting date. High engagement qualifying activity type names: 'Meeting', 'Call', 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'.
{% enddocs %}

{% docs int_organization_engagement_daily__last_low_engagement_cs_activity_date %}
Date of the last low engagement qualifying activity recorded in Gainsight, before the reporting date. Low engagement qualifying activity type names: 'Email', 'Slack/WhatsApp'.
{% enddocs %}

{% docs int_client_intelligence_account__last_cs_high_exec_activity_date %}
Date of last activity registered in cs lead by a CS director on a L1 account or lead by a CS manager on a L2 account or lead by a CSM on a L3 account.
{% enddocs %}

{% docs int_client_intelligence_account__active_product_list %}
Number of products the account had revenue on in the last month
{% enddocs %}

{% docs int_client_intelligence_account__active_product_list_6_months_ago %}
Number of products the account had revenue on between 5 and 6 months ago, for growth comparisons
{% enddocs %}

{% docs int_client_intelligence_account__churned_sub_reason %}
Churned sub reason from Gainsight
{% enddocs %}

{% docs int_client_intelligence_account__open_opportunities %}
Number of currently open opportunities
{% enddocs %}

{% docs int_client_intelligence_account__won_opportunities_last_90_days %}
Number of opportunities that have been won in the last 90 days
{% enddocs %}

{% docs int_client_intelligence_account__saas_revenue_last_month %}
Sum of SaaS revenue in the last month
{% enddocs %}

{% docs int_client_intelligence_account__saas_revenue_last_6_months %}
Sum of SaaS revenue in the last 6 months
{% enddocs %}

{% docs int_client_intelligence_account__saas_revenue_6_months_ago %}
Sum of SaaS revenue between 6 months ago and 5 months ago
{% enddocs %}

{% docs int_client_intelligence_account__first_saas_revenue_date %}
Date when the account first had SaaS revenue
{% enddocs %}

{% docs int_client_intelligence_account__last_saas_revenue_date %}
Date when the account last had SaaS revenue
{% enddocs %}

{% docs int_client_intelligence_account__account_access_email_chain %}
List of emails of the people that are in the Account team in Salesforce and their hierarchy above(manager, direct, etc) 
{% enddocs %}

{% docs int_client_intelligence_account__account_priority %}
Priority based on urgency to scrape the account:
0 - Prospect requested a demo
1 - Prospect deemed Marketing Qualified
2 - The account has an open opportunity
3 - Existing customer account
4 - The account is owned by a user in Sales (Sales Role is not null)
5 - Everybody else - don't need to be scraped
{% enddocs %}

{% docs int_client_intelligence_account__last_gong_call_link %}
Link to gong tool of the conversation.
{% enddocs %}

{% docs int_client_intelligence_account__overdue_invoices %}
Total number of overdue invoices
{% enddocs %}

{% docs int_client_intelligence_account__count_total_contracts_active %}
Total count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_ic_contracts_active %}
Total IC count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_cor_contracts_active %}
Total COR count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_peo_contracts_active %}
Total PEO count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_eor_contracts_active %}
Total EOR count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_gp_contracts_active %}
Total GP count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__count_usp_contracts_active %}
Total USP count of active contracts today
{% enddocs %}

{% docs int_client_intelligence_account__last_activity_at %}
Date of the last activity for the account.
{% enddocs %}