{% docs vitally_accounts_history__sf_account_id %}
Salesforce account ID (coming from accounts object).
{% enddocs %}

{% docs vitally_accounts_history__admin_link %}
Concatenated link to access admin organization profile directly.
{% enddocs %}

{% docs vitally_accounts_history__last_login %}
Timestamp for the most recent login to admin across clients at an organization.
{% enddocs %}

{% docs vitally_accounts_history__billing_country_code %}
Billing country code (from salesforce accounts object).
{% enddocs %}

{% docs vitally_accounts_history__is_auto_billing_enabled %}
True/False flag representing if an organization has an auto billing configuration present.
{% enddocs %}

{% docs vitally_accounts_history__integrations %}
A list aggregation for distinct combinations of integrations and their related status.
{% enddocs %}

{% docs vitally_accounts_history__source %}
Lead source from which we acquired this organization (coming from salesforce accounts object).
* Example:
  * Inbound
  * Outbound
  * Referral
  * Other
{% enddocs %}

{% docs vitally_accounts_history__company_segment %}
Segment based on the company size.
*Example:
  * SMB
  * MM
  * ENT
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner_id %}
Organization's account owner ID (coming from salesforce).
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner %}
Account owner name.
{% enddocs %}

{% docs vitally_accounts_history__sf_account_owner_email %}
Account owner email.
{% enddocs %}

{% docs vitally_accounts_history__sf_csm_id %}
Organization's CSM ID (coming from salesforce).
{% enddocs %}

{% docs vitally_accounts_history__sf_csm %}
CSM name.
{% enddocs %}

{% docs vitally_accounts_history__sf_csm_email %}
CSM email.
{% enddocs %}

{% docs vitally_accounts_history__positive_csat_ratings %}
The percentage of positive csat ratings for an organisation. 
A user in a organisation gives a customer satisfaction rating for a Deel product. 
Every 'good' rating is counted towards the organisation overall csat rating. 
i.e. Total 'good' ratings/total ratings tied to an organisation.
{% enddocs %}

{% docs vitally_accounts_history__client_positive_csat_ratings %}
The percentage of positive csat ratings for an organisation specifically by the client. 
The client in the organisation (i.e. category = client) gives a customer satisfaction rating for a Deel product. 
Every 'good' rating is counted towards the organisation overall csat rating. 
i.e. Total 'good' ratings where category = client/total ratings tied to an organisation where category = client
{% enddocs %}

{% docs vitally_accounts_history__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}

{% docs vitally_accounts_history__latest_active_contracts_change %}
Percent (%) change in active contracts between the end of the previous month and the current date.
{% enddocs %}

{% docs vitally_accounts_history__latest_paid_contracts_change %}
Percent (%) change in paid contracts between the previous month and the current month.
{% enddocs %}

{% docs vitally_accounts_history__latest_paid_contracts_diff %}
Difference in number of contracts between the previous month and the current month.
{% enddocs %}

{% docs vitally_accounts_history__count_ic_addressable_terminations %}
Number of IC terminations created in the last completed day. Only counting for addressable terminations (11, 12), and milestone, payg, and fixed contracts.
{% enddocs %}

{% docs vitally_accounts_history__count_of_distinct_products_active %}
Total number of active product types for an organisation
i.e. how many different contract types are they using between EOR, Milestone, Fixed, PAYG, Shield
{% enddocs %}

{% docs vitally_accounts_history__count_total_six_month_created_contracts_active %}
Total number of active contracts created and started in the past 6 completed months per org.
{% enddocs %}

{% docs vitally_accounts_history__count_new_contracts %}
Total number of contracts from Deel platform in status new.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_client_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_client_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_contractor_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_contractor_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_waiting_for_employee_sign_contracts %}
Total number of contracts from Deel platform in status waiting_for_employee_sign.
{% enddocs %}

{% docs vitally_accounts_history__count_amends_req_sign %}
Number of shielded contracts in amending state, and pending provider signature.
{% enddocs %}

{% docs vitally_accounts_history__amends_req_sign %}
List aggregation of shielded contract OIDs requiring amendment signature.
{% enddocs %}

{% docs vitally_accounts_history__count_contracts_req_sign %}
Number of shielded contracts pending provider signature.
{% enddocs %}

{% docs vitally_accounts_history__contracts_req_sign %}
List aggregation of shielded contract OIDs requiring provider signature.
{% enddocs %}
