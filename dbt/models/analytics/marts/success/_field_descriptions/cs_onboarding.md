# cs_onboarding

{% docs cs_onboarding__activated_contracts %}
Number of activated contracts within the success plan scope - by product.
{% enddocs %}

{% docs cs_onboarding__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price.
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

{% docs cs_onboarding__is_onboarding_completed %}
Returns TRUE if Actual Go-Live Date Corrected exists.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time %}
Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Sales Expected Go-Live Date.
* PEO: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
* GP/Embedded Payroll: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time_excluding_delays %}
Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Sales Expected Go-Live Date.
* PEO: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
* GP/Embedded Payroll: On time if Actual Go-Live Date Corrected is in the same or earlier month as Sales Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Current Expected Go-Live Date.
* PEO: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
* GP/Embedded Payroll: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery_excluding_delays %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_commitment_delivery:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected is within 35 days of Current Expected Go-Live Date.
* PEO: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
* GP/Embedded Payroll: On time if Actual Go-Live Date Corrected is in the same or earlier month as Current Expected Go-Live Date.
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed_sales %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Sales Expected Go-Live Date
* PEO, GP, Embedded Payroll: Actual Go-Live Month Corrected (or Current Month, if it hasn't gone live yet) is later than Sales Expected Go-Live Month
{% enddocs %}

{% docs cs_onboarding__is_onboarding_delayed_current %}
Depends on the success plan type, and returns TRUE if:
* Core, IC, EOR & COR: Actual Go-Live Date Corrected (or Current Date, if it hasn't gone live yet) is more than 35 days beyond Current Expected Go-Live Date
* PEO, GP, Embedded Payroll: Actual Go-Live Month Corrected (or Current Month, if it hasn't gone live yet) is later than Current Expected Go-Live Month
{% enddocs %}

{% docs cs_onboarding__actual_go_live_date_corrected %}
This date represents the end of the implementation and depends on the project type:
* Core, IC, EOR & COR: Closed Date.
* PEO: First PEO Regular Cycle Start Date.
* GP/Embedded Payroll: First Regular Payroll Cycle Generation Date.
{% enddocs %}