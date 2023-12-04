
# base_organization.sql

{% docs base_organization__legal_company_name_clean %}
Gets the Legal_company_name column or if its empty then  the Name column. This is the final Legal company name
{% enddocs %}

{% docs base_organization__organization_payment_terms_id %}
{% enddocs %}

{% docs base_organization__poc_profile_id %}
{% enddocs %}

{% docs base_organization__organization_admin_emails %}
{% enddocs %}

{% docs base_organization__team_manager_emails %}
{% enddocs %}

{% docs base_organization__legal_entity_country_code %}
Country code of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__legal_entity_province %}
Province of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__legal_entity_city %}
City of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__poc_first_name %}
{% enddocs %}

{% docs base_organization__poc_last_name %}
{% enddocs %}

{% docs base_organization__poc_email %}
{% enddocs %}

{% docs base_organization__poc_phone_number %}
{% enddocs %}

{% docs base_organization__netx_description %}
{% enddocs %}

{% docs base_organization__netx_type %}
{% enddocs %}

{% docs base_organization__netx_status %}
{% enddocs %}

{% docs base_organization__netx_days_until_payment_due %}
This field flags clients who have payment terms enabled on platform & type of terms (Net 15 or Net 30). This will return the count of days until the next payment due.
{% enddocs %}

{% docs base_organization__count_entities %}
Number of entities the organization has
{% enddocs %}

{% docs base_organization__average_ticket_sentiment %}
Average user sentiment of the Zendesk support tickets associated to this organization (client, employees, contractors) 
over the past 3 months.
{% enddocs %}

{% docs base_organization__churn_predicted_probability %}
Probability that an organization is going to churn in an upcoming month
{% enddocs %}

{% docs base_organization__is_auto_billing_enabled %}
True/False flag representing if an organization has an auto billing configuration present
{% enddocs %}

{% docs base_organization__is_using_api %}
True if organization uses API
{% enddocs %}

{% docs base_organization__is_churn %}
True/False - if the the last payment for this organization was made more than 2 month ago then it is considered churned
{% enddocs %}

{% docs base_organization__is_tfour_release %}
Is the organization part of the tier 4 release from the growth team
{% enddocs %}

{% docs base_organization__first_payment_date_including_deposits %}
Date of the first payment per organization (including deposits and type PAYMENT)
{% enddocs %}

{% docs base_organization__first_deposit_date %}
Date of the first paid deposit per organization
{% enddocs %}

{% docs base_organization__first_payment_date %}
Date of the first paid invoice per organization (only consider type PAYMENT)
{% enddocs %}

{% docs base_organization__last_payment_date %}
Date of the last paid invoice per organization (only consider type PAYMENT)
{% enddocs %}

{% docs base_organization__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}

{% docs base_organization__max_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs base_organization__churn_predicted_at %}
Timestamp that the predicted churn probability was recorded in our database
{% enddocs %}

{% docs base_organization__first_due_date %}
{% enddocs %}

{% docs base_organization__ea_redlining_enabled_date %}
{% enddocs %}

{% docs base_organization__msa_client_first_signature_timestamp %}
Timestamp when client signed MSA for the first time. Data is taken from table EORAddons.
{% enddocs %}


# base_payment_transactions

{% docs base_payment_transactions__amount %}
Transaction amount, multiplied by -1
{% enddocs %}

{% docs base_payment_transactions__fixerio_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs base_payment_transactions__first_status_change_by_agent_timestamp %}
Timestamp of first status change by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_completed_timestamp %}
Timestamp when status changed to completed by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_in_progress_timestamp %}
Timestamp when status changed to in progress by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_skipped_timestamp %}
Timestamp when status changed to skipped by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_pending_timestamp %}
Timestamp when status changed to pending by agent
{% enddocs %}

{% docs base_payment_transactions__hours_to_first_status_change_by_agent %}
Number of hours from created to first status change by agent
{% enddocs %}

{% docs base_payment_transactions__is_first_status_change_duration_sla_breached %}
Whether or not the time to first status change by agent breaches SLA
{% enddocs %}

{% docs base_payment_transactions__hours_to_completed_by_agent %}
Number of hours from created to completed by agent
{% enddocs %}

{% docs base_payment_transactions__is_completed_duration_sla_breached %}
Whether or not the time to compelted by agent breaches SLA
{% enddocs %}
