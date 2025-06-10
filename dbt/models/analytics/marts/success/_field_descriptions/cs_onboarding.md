# cs_onboarding

{% docs cs_onboarding__activated_contracts %}
Number of activated contracts contracts with first generated invoice within the success plan scope (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
* GP, PEO, USP: Between Actual Go-Live Month (or Current Expected Go-Live Month) and Closed Month + 3 months.
* Other: Between Current Expected Go-Live Month / OF Go-Live Month and Closed Month + 3 months.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_project_duration %}
Number of activated contracts contracts with first generated invoice within the duration of the success plan (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
* GP, PEO, USP: Between Actual Go-Live Date (or Current Expected Go-Live Date) and Closed Date.
* Other: Between Current Expected Go-Live Date / OF Expected Go-Live Date and Closed Date.
{% enddocs %}

{% docs cs_onboarding__activated_contracts_first_cycle %}
Number of activated contracts contracts with first generated invoice within the first cycle of the success plan (by product). In case there are no generated invoices, default to First Revenue Date / Activation Date / Creation Date - in this order:
* GP, PEO, USP: Within Actual Go-Live Month (or Current Expected Go-Live Month / OF Expected Go-Live Month).
* Other: Within Current Expected Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price.
{% enddocs %}

{% docs cs_onboarding__days_obm_assigned_to_first_status_movement %}
Number of days between Created Date and First Status Movement Date.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_go_live %}
Number of days between Active Date and Actual Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay %}
Number of delayed days (based on Target Go-Live Date).
{% enddocs %}

{% docs cs_onboarding__days_onboarding_delay_forecast %}
Predicted number of delayed days (based on Current Expected Go-Live Date being after Delay Cutoff Date).
{% enddocs %}

{% docs cs_onboarding__is_included_in_delay_analysis %}
Flag determining whether the success plan should be included in any analysis regarding onboarding delays (based on Target Go-Live Date). Returns TRUE if the Delay Cutoff Date (Target) has already been reached, and if the Success Plan Type is in ('Core', 'COR', 'EOR', 'IC', 'PEO', 'Embedded Payroll', 'Managed USP').
{% enddocs %}

{% docs cs_onboarding__is_onboarding_completed %}
Returns TRUE if Actual Go-Live Date exists.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time %}
Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Target Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Target Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time_excluding_delays %}
Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Sales Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Sales Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery_excluding_delays %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_commitment_delivery:
* Core, IC, EOR & COR: Actual Go-Live Date is within 35 days of Current Expected Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: On time if Actual Go-Live Date is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR: Actual Go-Live Date (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Target Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: Actual Go-Live Month (or Current Month, if it hasn't gone live yet) is later than Target Go-Live Month.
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

{% docs cs_onboarding__delay_cutoff_date_target %}
This date represents the cutoff point from which a success plan is considered delayed (based on Target Go-Live Date):
* Core, IC, EOR & COR: 35+ days after Target Go-Live Date.
* PEO, GP, Embedded Payroll, Managed USP: After Go-Live Month.
{% enddocs %}

{% docs cs_onboarding__actual_go_live_date %}
True Go-live Date marked by product-specific indicators confirming client is live with intended scope:
* Core, IC, EOR & COR: Closed Date.
* PEO: First PEO Regular Cycle Start Date.
* GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
{% enddocs %}

{% docs cs_onboarding__actual_core_go_live_date %}
True Go-live Date marked by product-specific indicators confirming client is live with intended scope:
* Core, IC, EOR & COR: Contract attribution date of the contract marking at least 80% of the OBM-indicated first pay-cycle quantity.
* PEO: First PEO Regular Cycle Start Date.
* GP, Embedded Payroll, Managed USP: First Regular Approved Cycle Start Date.
{% enddocs %}