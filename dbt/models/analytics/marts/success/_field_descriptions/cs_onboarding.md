# cs_onboarding

{% docs cs_onboarding__activated_contracts %}
Number of activated contracts within the success plan scope - by product.
{% enddocs %}

{% docs cs_onboarding__realized_mrr %}
Calculated field by product for the realized MRR. It is determined by multiplying the activated contracts by the sales price.
{% enddocs %}

{% docs cs_onboarding__days_implementation_completion %}
Number of days between the actual start date and the go live date of an implementation.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time %}
Boolean that determines whether a success plan was completed on time. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
* Core, IC, EOR & COR: On time if closed_date is within 35 days of expected_first_payroll_start_date.
* PEO: On time if the first PEO regular cycle starts in the same or earlier month as expected_first_payroll_start_date.
* GP/Embedded Payroll: On time if the first payroll cycle is generated in the same or earlier month as expected_first_payroll_start_date.
{% enddocs %}

{% docs cs_onboarding__is_completed_on_time_excluding_delays %}
Boolean that determines whether a success plan was completed on time, excluding OBM preventable delays. If there is at least 1 JIRA ticket where is_delay_obm_preventable = 'Yes' associated with the organization, it defaults to TRUE. Otherwise, it follows the same logic as is_completed_on_time:
* Core, IC, EOR & COR: On time if closed_date is within 35 days of expected_first_payroll_start_date.
* PEO: On time if the first PEO regular cycle starts in the same or earlier month as expected_first_payroll_start_date.
* GP/Embedded Payroll: On time if the first payroll cycle is generated in the same or earlier month as expected_first_payroll_start_date.
{% enddocs %}

{% docs cs_onboarding__is_commitment_delivery %}
Boolean that determines whether a success plan counted towards the monthly commitment delivery. The evaluation is based on the type of success plan (core, ic, eor, cor, peo, gp, or embedded payroll) and associated milestone dates. The key conditions are:
`Core, IC, EOR & COR`: On time if closed_date is within 35 days of planned_go_live_date.
`PEO`: On time if the first PEO regular cycle starts in the same or earlier month as planned_go_live_date.
`GP/Embedded Payroll`: On time if the first payroll cycle is generated in the same or earlier month as planned_go_live_date.
{% enddocs %}

{% docs cs_onboarding__actual_go_live_date_corrected %}
This date represents the end of the implementation (and depends on the project type).
{% enddocs %}