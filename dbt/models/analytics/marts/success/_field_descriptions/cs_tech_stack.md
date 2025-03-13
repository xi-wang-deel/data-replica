# cs_tech_stack

{% docs cs_tech_stack__unique_key %}
Unique key of the model, granular to reporting date & organization ID.
{% enddocs %}

{% docs cs_tech_stack__account_id %}
Organization identifier in Salesforce.
{% enddocs %}

{% docs cs_tech_stack__organization_id %}
Organization identifier (internal).
{% enddocs %}

{% docs cs_tech_stack__csm_id_current %}
Identifier for the organization's current CSM.
{% enddocs %}

{% docs cs_tech_stack__csm_id %}
Identifier for the organization's current CSM.
{% enddocs %}

{% docs cs_tech_stack__reporting_date %}
Date to which the information on the table refers.
{% enddocs %}

{% docs cs_tech_stack__onboarding_completion_date %}
Date when the organization completed the onboarding process.
{% enddocs %}

{% docs cs_tech_stack__last_hris_provider_update %}
Date of the last change to the HRIS tech stack fields.
{% enddocs %}

{% docs cs_tech_stack__last_contractor_eor_provider_update %}
Date of the last change to the Contractor / EOR tech stack field.
{% enddocs %}

{% docs cs_tech_stack__last_global_payroll_provider_update %}
Date of the last change to the GP tech stack fields.
{% enddocs %}

{% docs cs_tech_stack__last_domestic_payroll_provider_update %}
Date of the last change to the DP tech stack fields.
{% enddocs %}

{% docs cs_tech_stack__last_applicant_tracking_provider_update %}
Date of the last change to the Applicant Tracking tech stack fields.
{% enddocs %}

{% docs cs_tech_stack__is_last_available_reporting_date %}
Defines if the Reporting Date corresponds to the last available (to be used as a filter in Looker in order to see the latest data).
{% enddocs %}

{% docs cs_tech_stack__is_active_in_month %}
Defines if organization is classified as Active by CS standpoint. Has already generated SaaS revenue and is not churned or churning in the month of the reporting date.
{% enddocs %}

{% docs cs_tech_stack__is_onboarding_complete %}
Defines if organization has completed the onboarding process by the reporting date.
{% enddocs %}

{% docs cs_tech_stack__is_escalations_only %}
Defines if organization's CSM Journey is 'Escalations Only'.
{% enddocs %}

{% docs cs_tech_stack__is_month_last_day_or_yesterday %}
Boolean that flags whether or not the Reporting Date corresponds to the last day of the month or to the previous day (compared to the current date).
{% enddocs %}

{% docs cs_tech_stack__is_included_in_portfolio %}
Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment).
{% enddocs %}

{% docs cs_tech_stack__is_hris_provider_known %}
Flag stating whether or not the organization's HRIS provider is known.
{% enddocs %}

{% docs cs_tech_stack__is_hris_provider_high_risk_competitor %}
Flag to determine whether or not the organization's HRIS provider is one of our high risk competitors.
{% enddocs %}

{% docs cs_tech_stack__is_hris_provider_deel %}
Flag to determine whether or not the organization's HRIS provider is Deel.
{% enddocs %}

{% docs cs_tech_stack__is_contractor_eor_provider_known %}
Flag stating whether or not the organization's Contractor / EOR provider is known.
{% enddocs %}

{% docs cs_tech_stack__is_contractor_eor_provider_high_risk_competitor %}
Flag to determine whether or not the organization's Contractor / EOR provider is one of our high risk competitors.
{% enddocs %}

{% docs cs_tech_stack__is_contractor_eor_provider_deel %}
Flag to determine whether or not the organization's Contractor / EOR provider is Deel.
{% enddocs %}

{% docs cs_tech_stack__is_global_payroll_provider_known %}
Flag stating whether or not the organization's GP provider is known.
{% enddocs %}

{% docs cs_tech_stack__is_global_payroll_provider_high_risk_competitor %}
Flag to determine whether or not the organization's GP provider is one of our high risk competitors.
{% enddocs %}

{% docs cs_tech_stack__is_global_payroll_provider_deel %}
Flag to determine whether or not the organization's GP provider is Deel.
{% enddocs %}

{% docs cs_tech_stack__is_domestic_payroll_provider_known %}
Flag stating whether or not the organization's DP provider is known.
{% enddocs %}

{% docs cs_tech_stack__is_domestic_payroll_provider_high_risk_competitor %}
Flag to determine whether or not the organization's DP provider is one of our high risk competitors.
{% enddocs %}

{% docs cs_tech_stack__is_domestic_payroll_provider_deel %}
Flag to determine whether or not the organization's DP provider is Deel.
{% enddocs %}

{% docs cs_tech_stack__is_applicant_tracking_provider_known %}
Flag stating whether or not the organization's Applicant Tracking provider is known.
{% enddocs %}

{% docs cs_tech_stack__is_applicant_tracking_provider_high_risk_competitor %}
Flag to determine whether or not the organization's Applicant Tracking provider is one of our high risk competitors.
{% enddocs %}

{% docs cs_tech_stack__is_applicant_tracking_provider_deel %}
Flag to determine whether or not the organization's Applicant Tracking provider is Deel.
{% enddocs %}

{% docs cs_tech_stack__has_high_risk_competitor %}
Flag to determine whether or not the organization uses any high risk competitor across their tech stack.
{% enddocs %}

{% docs cs_tech_stack__has_deel %}
Flag to determine whether or not the organization uses Deel across their tech stack.
{% enddocs %}

{% docs cs_tech_stack__is_last_hris_provider_update_more_than_6_months_old_or_missing %}
Flag stating whether or not the date of the last change to the HRIS tech stack fields is more than 6 months in the past.
{% enddocs %}

{% docs cs_tech_stack__is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing %}
Flag stating whether or not the date of the last change to the Contractor / EOR tech stack field is more than 6 months in the past.
{% enddocs %}

{% docs cs_tech_stack__is_last_global_payroll_provider_update_more_than_6_months_old_or_missing %}
Flag stating whether or not the date of the last change to the GP tech stack fields is more than 6 months in the past.
{% enddocs %}

{% docs cs_tech_stack__is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing %}
Flag stating whether or not the date of the last change to the DP tech stack fields is more than 6 months in the past or whether the field is missing.
{% enddocs %}

{% docs cs_tech_stack__is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing %}
Flag stating whether or not the date of the last change to the Applicant Tracking tech stack field is more than 6 months in the past or whether the field is missing.
{% enddocs %}

{% docs cs_tech_stack__has_any_field_more_than_6_months_old_or_missing %}
Flag to determine whether or not the organization has any tech stack field whose last update was more than 6 months before the reporting date or is missing.
{% enddocs %}

{% docs cs_tech_stack__has_all_fields_less_than_6_months_old %}
Flag to determine whether or not the organization has had all tech stack fields updated within the 6 months prior to the reporting date.
{% enddocs %}

{% docs cs_tech_stack__is_protected_client %}
Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score.
{% enddocs %}

{% docs cs_tech_stack__organization_name %}
Name of the organization.
{% enddocs %}

{% docs cs_tech_stack__organization_region %}
Region attributed to the organization's account owner.
{% enddocs %}

{% docs cs_tech_stack__organization_sub_region %}
Sub-region attributed to the organization's account owner.
{% enddocs %}

{% docs cs_tech_stack__csm_name_current %}
Name of the organization's current CSM.
{% enddocs %}

{% docs cs_tech_stack__csm_manager_name_current %}
Name of the manager of the organization's current CSM.
{% enddocs %}

{% docs cs_tech_stack__csm_segment_current %}
Organization's current segment.
{% enddocs %}

{% docs cs_tech_stack__csm_name %}
Name of the organization's CSM at the reporting date.
{% enddocs %}

{% docs cs_tech_stack__csm_manager_name %}
Name of the manager of the organization's CSM at the reporting date.
{% enddocs %}

{% docs cs_tech_stack__csm_segment %}
Organization's segment at the reporting date.
{% enddocs %}

{% docs cs_tech_stack__engagement_framework_status %}
Classifies the organization's engagement level into the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_main %}
Main CSM input for HRIS provider.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_other %}
Secondary CSM input for HRIS provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs cs_tech_stack__hris_provider_final %}
Concatenation of hris_provider_main and hris_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_final_clean %}
Normalisation of HRIS provider input.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_final_clean_simplified %}
Aggregation of HRIS provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_final_clean_aggregated %}
Aggregation of HRIS provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs cs_tech_stack__hris_provider_risk_level %}
Level of risk associated with the organization's HRIS provider.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider %}
Main CSM input for Contractor / EOR provider.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider_final %}
Defaulting contractor_eor_provider to null if there is no information.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider_final_clean %}
Normalisation of Contractor / EOR provider input.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider_final_clean_simplified %}
Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider_final_clean_aggregated %}
Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs cs_tech_stack__contractor_eor_provider_risk_level %}
Level of risk associated with the organization's Contractor / EOR provider.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_main %}
Main CSM input for GP provider.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_other %}
Secondary CSM input for GP provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_final %}
Concatenation of global_provider_main and global_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_final_clean %}
Normalisation of GP provider input.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_final_clean_simplified %}
Aggregation of GP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_final_clean_aggregated %}
Aggregation of GP provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs cs_tech_stack__global_payroll_provider_risk_level %}
Level of risk associated with the organization's GP provider.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_main %}
Main CSM input for DP provider.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_other %}
Secondary CSM input for DP provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_final %}
Concatenation of domestic_provider_main and domestic_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_final_clean %}
Normalisation of DP provider input.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_final_clean_simplified %}
Aggregation of DP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_final_clean_aggregated %}
Aggregation of DP provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs cs_tech_stack__domestic_payroll_provider_risk_level %}
Level of risk associated with the organization's DP provider.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider %}
Main CSM input for Applicant Tracking provider.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider_final %}
Defaulting applicant_tracking_provider to null if there is no information.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider_final_clean %}
Normalisation of Applicant Tracking provider input.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider_final_clean_simplified %}
Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider_final_clean_aggregated %}
Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs cs_tech_stack__applicant_tracking_provider_risk_level %}
Level of risk associated with the organization's Applicant Tracking provider.
{% enddocs %}

{% docs cs_tech_stack__risk_level_final %}
Level of risk associated with the organization as a whole, corresponding to the highest risk level across the organization's tech stack.
{% enddocs %}

{% docs cs_tech_stack__engagement_framework_score %}
Classifies the organization's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration.
{% enddocs %}

{% docs cs_tech_stack__open_opportunities %}
Number of open opportunities for the organization as of the Reporting Date.
{% enddocs %}

{% docs cs_tech_stack__days_since_last_hris_provider_update %}
Number of days between the date of the last change to the HRIS tech stack fields and the reporting date.
{% enddocs %}

{% docs cs_tech_stack__days_since_last_contractor_eor_provider_update %}
Number of days between the date of the last change to the Contractor / EOR tech stack field and the reporting date.
{% enddocs %}

{% docs cs_tech_stack__days_since_last_global_payroll_provider_update %}
Number of days between the date of the last change to the GP tech stack fields and the reporting date.
{% enddocs %}

{% docs cs_tech_stack__days_since_last_domestic_payroll_provider_update %}
Number of days between the date of the last change to the DP tech stack fields and the reporting date.
{% enddocs %}

{% docs cs_tech_stack__days_since_last_applicant_tracking_provider_update %}
Number of days between the date of the last change to the Applicant Tracking tech stack field and the reporting date.
{% enddocs %}

{% docs cs_tech_stack__tech_stack_completion %}
Percentage of known tech stack.
{% enddocs %}

{% docs cs_tech_stack__data_score %}
Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in).
{% enddocs %}

{% docs cs_tech_stack__fields_with_high_risk_competitor %}
Count of tech stack fields where a high risk competitor is identified.
{% enddocs %}

{% docs cs_tech_stack__risk_score %}
Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors).
{% enddocs %}

{% docs cs_tech_stack__tech_stack_score %}
Final tech stack score, consisting of the sum of the data_score and risk_score.
{% enddocs %}

