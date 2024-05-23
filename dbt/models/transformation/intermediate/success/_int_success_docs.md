{% docs int_churn_and_retention__analysed_month %}
Month that activity was recorded.
{% enddocs %}

{% docs int_churn_and_retention__contract_id %}
Contract ID from Deel platform.
{% enddocs %}

{% docs int_churn_and_retention__contract_activity_type %}
Contract churn activity label, derived from revenue changes month over month.

| Activity Type     | Description                                                         |
|-------------------|---------------------------------------------------------------------|
| new               | first month that both, contract and organization record revenue     |
| upsell            | an existing organization has a new contract                         |
| price up          | positive revenue change when compared to previous month             |
| flat              | either local or US based revenue is equal to previous month         |
| price down        | negative revenue change when compared to previous month             |
| at risk           | no revenue records* recorded for a first consecutive month          |
| no payment        | no revenue records* recorded for a second consecutive month         |
| return price up   | positive revenue change after contract labeled at risk              |
| return flat       | either local or US based revenue is equal to previous at risk month |
| return price down | negative revenue change after contract labeled at risk              |
| saved price up    | positive revenue change after contract labeled no payment           |
| saved flat        | US revenue is equal after contract labeled at risk                  |
| saved price down  | negative revenue change after contract labeled no payment           |
* no revenue records means that we have a lack of any records. If a contract records with $0 then we treat this as a realized record.
{% enddocs %}

{% docs int_churn_and_retention__contract_completed_at %}
Returns the contract completed_at value for months in which the completion data is greater than or equal to the given month
{% enddocs %}

{% docs int_churn_and_retention__is_contract_churn_final %}
True when churn event is latest activity from contract, meaning the contract did not return to generate revenue.
{% enddocs %}

{% docs int_churn_and_retention__organization_activity_type %}
Org churn activity label, derived from revenue and contract changes month over month.

| Activity Type      | Description                                                         |
|--------------------|---------------------------------------------------------------------|
| new                | organizations’ first month with revenue records                     |
| growth             | realized MRR is higher than the expected MRR (excluding flat MRR*)  |
| flat               | realized MRR is within +/-1 from expected MRR (excluding flat MRR*) |
| contraction        | realized MRR is less than the expected MRR (excluding flat MRR)     |
| at risk            | no contracts generated revenue and at least 1 is at risk            |
| return after risk  | an organization generates revenue after an at risk event            |
| churn              | no contracts generated revenue and all contracts show no payment    |
| return after churn | an organization generates new revenue after a churn event           |
* flat_MRR represents the change in revenue that occurs when either US or local revenue is equal to the month before. The assumption is that this revenue change in USD will be equal to the change caused from FX changes.
{% enddocs %}

{% docs int_churn_and_retention__is_org_churn_final %}
True when churn event is latest activity from organization, meaning the organization did not return to generate revenue.
{% enddocs %}

{% docs int_churn_and_retention__is_contract_free %}
True if previous record from contract displayed revenue record with $0 dollars.
{% enddocs %}

{% docs int_churn_and_retention__is_discount_end %}
True when the previous month had $0, but now the contract has revenue over $0.
{% enddocs %}

{% docs int_churn_and_retention__contract_first_month %}
First month where the contracts had SaaS revenue records.
{% enddocs %}

{% docs int_churn_and_retention__is_contract_first_month %}
True when analysed month is equal to the contracts first month.
{% enddocs %}

{% docs int_churn_and_retention__is_contract_saved %}
True when the contract is returning after a churn (no payment) event.
{% enddocs %}

{% docs int_churn_and_retention__organization_id %}
Organization ID from Deel platform.
{% enddocs %}

{% docs int_churn_and_retention__org_first_month %}
First month where the organization had SaaS revenue records.
{% enddocs %}

{% docs int_churn_and_retention__is_org_first_month %}
True when analysed month is equal to the organizations first month.
{% enddocs %}

{% docs int_churn_and_retention__prev_org_churn_month %}
Previous month value in the case of returning after churn.
{% enddocs %}

{% docs int_churn_and_retention__revenue_stream %}
List aggregation of revenue streams recorded for a contract in a given month.
{% enddocs %}

{% docs int_churn_and_retention__local_currency %}
List aggregation of local currencies recorded for a contract in a given month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_expected %}
Number of contracts that were present at the end of he previous month, and expected in the current month. This includes at risk contracts from the previous month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_new %}
Number of contracts created in an orgs first month, or contracts returning after a churn (no payment) event.
{% enddocs %}

{% docs int_churn_and_retention__contracts_upsell %}
Number of contracts created by an existing organization.
{% enddocs %}

{% docs int_churn_and_retention__contracts_price_up %}
Number of contracts that displayed a positive change in revenue when compared to the previous month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_flat %}
Number of contracts that had no revenue change when comparing local or US revenues.
{% enddocs %}

{% docs int_churn_and_retention__contracts_price_down %}
Number of contracts that displayed a negative change in revenue when compared to the previous month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_at_risk %}
Number of contracts that displayed no revenue records for a single consecutive month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_no_payment %}
Number of contracts that displayed no revenue records for a second consecutive month.
{% enddocs %}

{% docs int_churn_and_retention__contracts_realized %}
Number of contracts that were not churned or at risk.
{% enddocs %}

{% docs int_churn_and_retention__contracts_retained %}
Number of contracts present at the beginning of a month and not churned.
{% enddocs %}

{% docs int_churn_and_retention__mrr_expected %}
SaaS revenue that is present at end of the previous month. This includes at risk MRR from the previous month.
{% enddocs %}

{% docs int_churn_and_retention__mrr_new %}
SaaS revenue collected during an organizations first month, or contracts returning after a churn event.
{% enddocs %}

{% docs int_churn_and_retention__mrr_upsell %}
SaaS revenue changes derived from contracts created at existing organizations.
{% enddocs %}

{% docs int_churn_and_retention__mrr_price_up %}
SaaS revenue changes from contracts that experienced a positive change when compared to the previous month.
{% enddocs %}

{% docs int_churn_and_retention__mrr_flat %}
SaaS revenue changes from flat contracts. This represents the FX changes when local or US payment remains constant.
{% enddocs %}

{% docs int_churn_and_retention__mrr_price_down %}
SaaS revenue changes from contracts that experienced a negative change when compared to the previous month.
{% enddocs %}

{% docs int_churn_and_retention__mrr_at_risk %}
SaaS revenue "possible loss" from contracts with no revenue records for a single consecutive month.
{% enddocs %}

{% docs int_churn_and_retention__mrr_no_payment %}
SaaS revenue loss from contracts with no revenue records for a second consecutive month.
{% enddocs %}

{% docs int_churn_and_retention__mrr_retained %}
SaaS revenue present at the beginning of a month and not churned.
{% enddocs %}

{% docs int_churn_and_retention__mrr_realized %}
SaaS revenues in a month that were not churned or at risk.
{% enddocs %}

{% docs int_churn_and_retention__mrr_diff %}
The change between expected and realized MRR in a given month.
{% enddocs %}

{% docs int_churn_and_retention__orgs_expected %}
The number of organization present in the last period, and expected in the current period. This includes at risk organizations from the previous period.
{% enddocs %}

{% docs int_churn_and_retention__orgs_new %}
Number of organizations entering the churn model in their first month, or returning after a churn event.
{% enddocs %}

{% docs int_churn_and_retention__orgs_growth %}
Number of organizations with realized MRR higher than the expected MRR.
{% enddocs %}

{% docs int_churn_and_retention__orgs_flat %}
Number of organizations with realized MRR equal to the expected MRR. Removing flat (FX) changes from the comparison.
{% enddocs %}

{% docs int_churn_and_retention__orgs_contraction %}
Number of organizations with realized MRR lower than the expected MRR.
{% enddocs %}

{% docs int_churn_and_retention__orgs_at_risk %}
Number of organization that had no contracts record SaaS revenue for a single month.
{% enddocs %}

{% docs int_churn_and_retention__orgs_return %}
Number of organization that returned after an at risk event.
{% enddocs %}

{% docs int_churn_and_retention__orgs_churned %}
Number of organization that had no contracts record SaaS revenue for a second consecutive month.
{% enddocs %}

{% docs int_churn_and_retention__orgs_retained %}
Number of organizations that were present at the end of the previous period, and not churned during the current month.
{% enddocs %}

{% docs int_churn_and_retention__orgs_active %}
Number of organizations that were present during a given month, an not at risk or churned.
{% enddocs %}

{% docs int_churn_and_retention__unique_key %}
Unique key representing a contract per organization per month.
{% enddocs %}











{% docs fact_churn_and_retention__contract_oid %}
Contract OID from Deel platform.
{% enddocs %}

{% docs fact_churn_and_retention__has_onboarding_assignment %}
Returns TRUE if assigned sf_csm_id value belongs to a salesforce user with sub_department_c equal to 'Onboarding'. The process dependency is that an organization assigned to an OBM is still in Onboarding, or no longer managed.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_wework %}
Boolean to mark whether the organization had at least 1 active wework pass at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_jira_client_escalated %} 
Returns TRUE if an Organization has a Client Escalation ticket created in JIRA during the given month. Utilzing only Issue Types in ('Scale Client Escalations', 'Client Escalation').
{% enddocs %}

{% docs fact_churn_and_retention__is_org_hofy %}
Boolean to mark whether the organization had at least 1 active hofy equipment at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_provided %}
Boolean to mark whether the organization had at least 1 active provided equipment at a given point in time. Non-hofy equipment given by the client externally.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_nda %}
Boolean to mark whether the organization had at least 1 active nda at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_travel_insurance %}
Boolean to mark whether the organization had at least 1 active travel insurance at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_dpa %}
Boolean to mark whether the organization had at least 1 active dpa at a given point in time.
{% enddocs %}

{% docs fact_churn_and_retention__is_org_shield %}
Boolean to mark whether the organization had at least 1 active shield contract at a given point in time.
{% enddocs %}










  
{% docs int_csat_typeform__org_country_key %}
For instances where we have a country_name from a GP survey, we create a JOIN key for combinations between organization and country.
{% enddocs %}


{% docs int_csat_typeform__question_title %}
Question string from survey.
{% enddocs %}

{% docs int_csat_typeform__question_category %}
Question string truncated to standardized text.
{% enddocs %}

{% docs int_csat_typeform__question_order %}
Order of question in survey.
{% enddocs %}

{% docs int_csat_typeform__is_last_submission %}
Is the last survey submitted per user and survey type.
{% enddocs %}

{% docs int_csat_typeform__is_last_platform_rating %}
Is last submission of a platform rating per user.
{% enddocs %}











{% docs int_csat_typeform_surveys__survey_id %}
Unique ID per survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__survey_score %}
String value denoting whether the CSAT survey had a positive(+) or negative(-) result.

See SQL section for case statement containing logic in field _survey_score_.
{% enddocs %}

{% docs int_csat_typeform_surveys__survey_score_numeric %}
Binary field representing positive surveys with a 1, and negative with a 0.
{% enddocs %}

{% docs int_csat_typeform_surveys__question1 %}
First question the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__answer1 %}
First answer of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__question2 %}
Second question of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__answer2 %}
Second answer of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__question3 %}
Third question of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__answer3 %}
Third answer of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__question4 %}
Fourth question of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__answer4 %}
Fourth answer of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__question5 %}
Fifth question of the survey.
{% enddocs %}

{% docs int_csat_typeform_surveys__answer5 %}
Fifth answer of the survey.
{% enddocs %}









{% docs int_csat_typeform_profile_latest__profile_latest_id %}
Surrogate key represent an organization per survey type.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__csm_rating %}
CSM rating on the last submission of a CSM CSAT per user.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__obm_rating %}
OBM rating on the last submission of a OBM CSAT per user.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__oboarding_rating %}
Onboarding rating on the last submission of a OBM CSAT per user.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__team_rating %}
Team rating on the last submission of a CSM CSAT per user.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__platform_rating %}
Platform rating on the last submission of a CSAT survey per user.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__last_csm_csat_submitted_at %}
Timestamp of latest submission for a CSM CSAT survey.
{% enddocs %}

{% docs int_csat_typeform_profile_latest__last_obm_csat_submitted_at %}
Timestamp of latest submission for an OBM CSAT survey.
{% enddocs %}

{% docs int_csat_typeform_profile_latest___last_scale_csat_submitted_at %}
Timestamp of latest submission for a Scale CSAT survey.
{% enddocs %}











{% docs int_vitally_objects__vitally_object_id %}
Unique ID of either task of note.
{% enddocs %}

{% docs int_vitally_objects__type %}
Type of object, including notes and tasks.
{% enddocs %}


# int_gainsight_success_plan

{% docs int_gainsight_success_plan__gs_manager_id %}
Gainsight manager id.
{% enddocs %}

{% docs int_gainsight_success_plan__country_code %}
Success plan country codes - applicable only for GP.
{% enddocs %}

{% docs int_gainsight_success_plan__owner_email %}
Gainsight user email of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__owner_name %}
Gainsight user name of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__manager_email %}
Gainsight user email of the manager of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__manager_name %}
Gainsight user name of the manager of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__is_cancelled %}
Returns TRUE if the Success Plan has a status of 'Cancelled'
{% enddocs %}

{% docs int_gainsight_success_plan__cancelled_date %}
Date that the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation.
{% enddocs %}


# int_gainsight_success_plan_by_product

{% docs int_gainsight_success_plan_by_product__product %}
Success plan product - extracted from the product specific fields, such as sales_price_cpq_peo. It is not available for each success plan.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_expected_total_quantity %}
Total expected sales quantity. Auto-populated from Salesforce. Unpivoted from product specific total expected sales quantities.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__employees_onboarded %}
Number of employees onboarded. Unpivoted from product specific number of employees onboarded.
{% enddocs %}

{% docs int_gainsight_success_plan_by_product__sales_price_cpq %}
Sales price in the first year from CPQ. Auto-populated from Salesforce. Unpivoted from product specific sales price in the first year from CPQ.
{% enddocs %}