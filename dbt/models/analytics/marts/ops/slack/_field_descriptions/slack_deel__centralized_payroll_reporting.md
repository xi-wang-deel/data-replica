# slack_deel__centralized_payroll_reporting

{% docs slack_deel__centralized_payroll_reporting__total_eor_payroll_cycles %}
The total number of EOR payroll cycles closed within the reporting week, calculated from the `eor_offcycle_payroll_requests` table. This metric is based on payroll events that are in a 'CLOSED' state.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__total_gp_payroll_cycles %}
The total number of GP payroll cycles completed within the reporting week, calculated from the `fact_offcycle_payroll_requests` table. This metric counts the payroll events that are in a 'COMPLETE' state.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__pct_csat_score_positive %}
The percentage of Zendesk tickets with a CSAT score of 4 or 5, calculated from the `zendesk_support_deel__satisfaction_rating` table.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__tickets_total_solved %}
The total number of Zendesk tickets solved within the reporting week, calculated from the `zendesk_support_deel__tickets_history_fact` table.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__pct_requester_wait_time_sla_tpt_tickets_adherence %}
The percentage of Zendesk tickets where the requester wait time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__tickets_pct_first_reply_time_sla_tickets_adherence %}
The percentage of Zendesk tickets where the first reply time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__tickets_pct_next_reply_time_sla_instances_adherence %}
The percentage of Zendesk tickets where the next reply time SLA was adhered to, calculated from the `zendesk_support_deel__tickets` table.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__total_jira_risks %}
The total number of JIRA risk tickets raised for the country payroll team for the specific week.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__total_active_contracts_eor %}
The total number of active EOR contracts within the reporting week, calculated from the `fact_contracts_activity` table, filtered by the 'eor' contract type group.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__total_active_contracts_gp %}
The total number of active GP contracts within the reporting week, calculated from the `fact_contracts_activity` table, filtered by the 'gp' contract type group.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__prm_capacity_per_country %}
The PRM capacity per country, calculated based on the distinct number of country assignments per PRM, as defined in the `prms_capacity` CTE.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__eor_ees_per_prm %}
The number of EOR employees per PRM, calculated as the total active EOR contracts divided by the PRM capacity per country.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__gp_ees_per_prm %}
The number of GP employees per PRM, calculated as the total active GP contracts divided by the PRM capacity per country.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__zd_solved_tickets_delta %}
The difference between the total number of tickets resolved in Zendesk and the total number of tickets solved, used to track discrepancies in ticket resolution.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__zd_frt_delta %}
The difference between Zendesk's first reply time SLA and the adherence to the first reply time SLA, used to track performance deviations.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__zd_nrt_delta %}
The difference between Zendesk's next reply time SLA and the adherence to the next reply time SLA, used to track performance deviations.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__zd_tpt_delta %}
The difference between Zendesk's solved tickets within 24 hours percentage and the requester's wait time SLA adherence, used to track performance discrepancies.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__zd_csat_delta %}
The difference between Zendesk's CSAT score for tickets with a score higher than 4 and the actual CSAT score adherence, used to track performance and customer satisfaction.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__odp_eor_cycles_delta %}
The difference between the total number of EOR payroll cycles and the actual EOR payroll cycles, used to track discrepancies in payroll processing.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__odp_gp_cycles_delta %}
The difference between the total number of GP payroll cycles and the actual GP payroll cycles, used to track discrepancies in payroll processing.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__eor_ees_by_prm_delta %}
The difference between the total number of EOR employees handled per PRM and the expected EOR employees per PRM, used to track discrepancies in employee management.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__gp_ees_by_prm_delta %}
The difference between the total number of GP employees handled per PRM and the expected GP employees per PRM, used to track discrepancies in employee management.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__jira_risks_delta %}
The difference between the total number of risk events in Jira and the total risks, used to track discrepancies in risk event reporting.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_zd_solved_tickets_delta_above_threshold %}
A boolean flag indicating if the difference between Zendesk's solved tickets and the actual tickets solved exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_zd_frt_delta_above_threshold %}
A boolean flag indicating if the difference between Zendesk's first reply time SLA and the actual adherence exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_zd_nrt_delta_above_threshold %}
A boolean flag indicating if the difference between Zendesk's next reply time SLA and the actual adherence exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_zd_tpt_delta_above_threshold %}
A boolean flag indicating if the difference between Zendesk's 24-hour ticket solve percentage and the actual adherence exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_zd_csat_delta_above_threshold %}
A boolean flag indicating if the difference between Zendesk's CSAT score for tickets with a score higher than 4 and the actual adherence exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_odp_eor_cycles_delta_above_threshold %}
A boolean flag indicating if the difference between the total EOR payroll cycles and the actual payroll cycles exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_odp_gp_cycles_delta_above_threshold %}
A boolean flag indicating if the difference between the total GP payroll cycles and the actual payroll cycles exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_eor_ees_by_prm_delta_above_threshold %}
A boolean flag indicating if the difference between the total number of EOR employees handled per PRM and the expected number of EOR employees per PRM exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_gp_ees_by_prm_delta_above_threshold %}
A boolean flag indicating if the difference between the total number of GP employees handled per PRM and the expected number of GP employees per PRM exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_jira_risks_delta_above_threshold %}
A boolean flag indicating if the difference between the total number of risk events in Jira and the actual risk events exceeds a 3% threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_reporting_submission_late %}
A boolean flag indicating if the submission reporting is late, based on the weekday of the reporting creation date, it is considered late if it was submitted after Tuesday.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__is_any_delta_above_threshold %}
This field is a boolean flag that indicates whether any of the KPIs being monitored in the reporting submission have a delta above the defined threshold.
{% enddocs %}

{% docs slack_deel__centralized_payroll_reporting__total_cases_delta_above_threshold %}
This field represents the total count of KPIs in the reporting submission where the delta is above the defined threshold.
{% enddocs %}