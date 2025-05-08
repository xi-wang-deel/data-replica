# cs_onboarding

{% docs cs_onboarding__activated_contracts %}
Number of contracts within the success plan scope by product, based on First Revenue Date (or Activated Date or Created Date) being:
* GP, PEO, USP: Between Actual Go-Live Month Corrected (or Current Expected Go-Live Month) and Closed Month + 3 months.
* Other: Between Sales Expected Go-Live Month and Closed Month + 3 months.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_project_duration %}
Number of contracts within the success plan scope by product, during the duration of the project:
* GP, PEO, USP: Between Actual Go-Live Date Corrected (or Current Expected Go-Live Date) and Closed Date.
* Other: Between Sales Expected Go-Live Date and Closed Date.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_first_cycle %}
Number of activated contracts within the success plan scope - by product:
* GP, PEO, USP: Within Actual Go-Live Month Corrected (or Current Expected Go-Live Month).
* Other: Within Sales Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price.
{% enddocs %}

{% docs cs_onboarding__days_obm_assigned_to_first_status_movement %}
Number of days between Created Date and First Status Movement Date.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_completion %}
Number of days between Active Date and Actual Go-Live Date Corrected.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay_sales %}
Number of delayed days (based on Sales Expected Go-Live Date).
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay_current %}
Number of delayed days (based on Current Expected Go-Live Date).
{% enddocs %}

{% docs cs_onboarding__is_included_in_delay_analysis_sales %}
Flag determining whether the success plan should be included in any analysis regarding onboarding delays (based on Sales Expected Go-Live Date). Returns TRUE if the Delay Cutoff Date (Sales GLD) has already been reached, and if the Success Plan Type is in ('Core', 'COR', 'EOR', 'IC', 'PEO', 'Embedded Payroll', 'Managed USP').
{% enddocs %}

{% docs cs_onboarding__is_included_in_delay_analysis_current %}
Flag determining whether the success plan should be included in any analysis regarding onboarding delays (based on Current Expected Go-Live Date). Returns TRUE if the Delay Cutoff Date (Current GLD) has already been reached, and if the Success Plan Type is in ('Core', 'COR', 'EOR', 'IC', 'PEO', 'Embedded Payroll', 'Managed USP').
{% enddocs %}

{% docs cs_onboarding__is_onboarding_completed %}
Returns TRUE if Actual Go-Live Date Corrected exists.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time %}
Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Sales Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time_excluding_delays %}
Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Sales Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery_excluding_delays %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_commitment_delivery:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed_sales %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Sales Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: Actual Go-Live Month Corrected (or Current Month, if it hasn't gone live yet) is later than Sales Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed_current %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: Actual Go-Live Month Corrected (or Current Month, if it hasn't gone live yet) is later than Current Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__is_client_delay %}
Flag indicating whether the success plan experienced any delays on the client's side.
{% enddocs %}

{% docs cs_onboarding__first_status_movement_date %}
Date when the success plan first moved status in 'Not Started Yet' / 'Not Started Yet OLD' to 'Planned' / 'Planned OLD' / 'In Progress'.
{% enddocs %}

{% docs cs_onboarding__delay_cutoff_date_sales %}
This date represents the cutoff point from which a success plan is considered delayed (based on Sales Expected Go-Live Date):
* Core, IC, EOR & COR: 35+ days after Sales Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: After Sales Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__delay_cutoff_date_current %}
This date represents the cutoff point from which a success plan is considered delayed (based on Current Expected Go-Live Date):
* Core, IC, EOR & COR: 35+ days after Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: After Current Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__actual_go_live_date_corrected %}
This date represents the end of the implementation and depends on the project type:
* Core, IC, EOR & COR: Closed Date.
* PEO: First PEO Regular Cycle Start Date.
* GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
{% enddocs %}