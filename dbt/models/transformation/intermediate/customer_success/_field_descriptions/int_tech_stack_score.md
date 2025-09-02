# int_tech_stack_score

{% docs int_tech_stack_score__unique_key %}
Unique key of the model, granular to reporting date & organization ID.
{% enddocs %}

{% docs int_tech_stack_score__is_hris_provider_known %}
Flag stating whether or not the organization's HRIS provider is known.
{% enddocs %}

{% docs int_tech_stack_score__is_hris_provider_high_risk_competitor %}
Flag to determine whether or not the organization's HRIS provider is one of our high risk competitors.
{% enddocs %}

{% docs int_tech_stack_score__is_hris_provider_deel %}
Flag to determine whether or not the organization's HRIS provider is Deel.
{% enddocs %}

{% docs int_tech_stack_score__is_contractor_eor_provider_known %}
Flag stating whether or not the organization's Contractor / EOR provider is known.
{% enddocs %}

{% docs int_tech_stack_score__is_contractor_eor_provider_high_risk_competitor %}
Flag to determine whether or not the organization's Contractor / EOR provider is one of our high risk competitors.
{% enddocs %}

{% docs int_tech_stack_score__is_contractor_eor_provider_deel %}
Flag to determine whether or not the organization's Contractor / EOR provider is Deel.
{% enddocs %}

{% docs int_tech_stack_score__is_global_payroll_provider_known %}
Flag stating whether or not the organization's GP provider is known.
{% enddocs %}

{% docs int_tech_stack_score__is_global_payroll_provider_high_risk_competitor %}
Flag to determine whether or not the organization's GP provider is one of our high risk competitors.
{% enddocs %}

{% docs int_tech_stack_score__is_global_payroll_provider_deel %}
Flag to determine whether or not the organization's GP provider is Deel.
{% enddocs %}

{% docs int_tech_stack_score__is_domestic_payroll_provider_known %}
Flag stating whether or not the organization's DP provider is known.
{% enddocs %}

{% docs int_tech_stack_score__is_domestic_payroll_provider_high_risk_competitor %}
Flag to determine whether or not the organization's DP provider is one of our high risk competitors.
{% enddocs %}

{% docs int_tech_stack_score__is_domestic_payroll_provider_deel %}
Flag to determine whether or not the organization's DP provider is Deel.
{% enddocs %}

{% docs int_tech_stack_score__is_applicant_tracking_provider_known %}
Flag stating whether or not the organization's Applicant Tracking provider is known.
{% enddocs %}

{% docs int_tech_stack_score__is_applicant_tracking_provider_high_risk_competitor %}
Flag to determine whether or not the organization's Applicant Tracking provider is one of our high risk competitors.
{% enddocs %}

{% docs int_tech_stack_score__is_applicant_tracking_provider_deel %}
Flag to determine whether or not the organization's Applicant Tracking provider is Deel.
{% enddocs %}

{% docs int_tech_stack_score__has_high_risk_competitor %}
Flag to determine whether or not the organization uses any high risk competitor across their tech stack.
{% enddocs %}

{% docs int_tech_stack_score__has_deel %}
Flag to determine whether or not the organization uses Deel across their tech stack.
{% enddocs %}

{% docs int_tech_stack_score__is_protected_client %}
Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score.
{% enddocs %}

{% docs int_tech_stack_score__csm_manager_name %}
Name of the manager of the organization's CSM at the reporting date.
{% enddocs %}

{% docs int_tech_stack_score__csm_segment %}
Organization's segment at the reporting date.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_final_clean %}
Normalisation of HRIS provider input.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_final_clean_simplified %}
Aggregation of HRIS provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_final_clean_aggregated %}
Aggregation of HRIS provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_risk_level %}
Level of risk associated with the organization's HRIS provider.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider_final_clean %}
Normalisation of Contractor / EOR provider input.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider_final_clean_simplified %}
Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider_final_clean_aggregated %}
Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider_risk_level %}
Level of risk associated with the organization's Contractor / EOR provider.
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_final_clean %}
Normalisation of GP provider input.
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_final_clean_simplified %}
Aggregation of GP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_final_clean_aggregated %}
Aggregation of GP provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_risk_level %}
Level of risk associated with the organization's GP provider.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_final_clean %}
Normalisation of DP provider input.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_final_clean_simplified %}
Aggregation of DP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_final_clean_aggregated %}
Aggregation of DP provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_risk_level %}
Level of risk associated with the organization's DP provider.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider_final_clean %}
Normalisation of Applicant Tracking provider input.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider_final_clean_simplified %}
Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider_final_clean_aggregated %}
Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘3. competitor’.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider_risk_level %}
Level of risk associated with the organization's Applicant Tracking provider.
{% enddocs %}

{% docs int_tech_stack_score__risk_level_final %}
Level of risk associated with the organization as a whole, corresponding to the highest risk level across the organization's tech stack.
{% enddocs %}

{% docs int_tech_stack_score__tech_stack_completion %}
Percentage of known tech stack.
{% enddocs %}

{% docs int_tech_stack_score__data_score %}
Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in).
{% enddocs %}

{% docs int_tech_stack_score__fields_with_high_risk_competitor %}
Count of tech stack fields where a high risk competitor is identified.
{% enddocs %}

{% docs int_tech_stack_score__risk_score %}
Score for (lack of) churn risk (1 point for each of the 4 tech stack fields (ATS field is not included in the Risk Score), if they are not one of the main competitors).
{% enddocs %}

{% docs int_tech_stack_score__consolidation_score %}
Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed.
{% enddocs %}

{% docs int_tech_stack_score__tech_stack_score %}
Final tech stack score, consisting of the sum of the data_score, risk_score and consolidation_score.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_main %}
Main CSM input for HRIS provider.
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_other %}
Secondary CSM input for HRIS provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs int_tech_stack_score__hris_provider_final %}
Concatenation of hris_provider_main and hris_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider %}
Main CSM input for Contractor / EOR provider.
{% enddocs %}

{% docs int_tech_stack_score__contractor_eor_provider_final %}
Defaulting contractor_eor_provider to null if there is no information.
{% enddocs %}


{% docs int_tech_stack_score__global_payroll_provider_main %}
Main CSM input for GP provider.
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_other %}
Secondary CSM input for GP provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs int_tech_stack_score__global_payroll_provider_final %}
Concatenation of global_provider_main and global_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_main %}
Main CSM input for DP provider.
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_other %}
Secondary CSM input for DP provider (used to provide more detail when the provider is not deel / one of our main competitors).
{% enddocs %}

{% docs int_tech_stack_score__domestic_payroll_provider_final %}
Concatenation of domestic_provider_main and domestic_provider_other, defaulting either of them to null if there is no information.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider %}
Main CSM input for Applicant Tracking provider.
{% enddocs %}

{% docs int_tech_stack_score__applicant_tracking_provider_final %}
Defaulting applicant_tracking_provider to null if there is no information.
{% enddocs %}
