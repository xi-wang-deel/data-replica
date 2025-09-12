# int_zendesk_support_deel__tickets


## IDs
{% docs int_zendesk_support_deel__tickets__assignee_id %}
Unique Identifier of the user currently assigned to the ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__follow_up_from_ticket_id_cleaned %}
Follow-up ticket ID cleaned: keeps the follow-up ticket ID as is.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__transferred_from_ticket_id_cleaned %}
Transferred ticket ID cleaned: only the transferred ticket ID if the ticket was not a follow-up.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__escalated_from_ticket_id_cleaned %}
Escalated ticket ID cleaned: only the original escalated ticket ID if the ticket was not transferred or followed up.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__internal_request_original_ticket_id %}
If the ticket is the result of an internal request then the unique identifier of the ticket that triggered this request
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__feedback_agent_id %}
Unique identifier of the agent giving feedback (from agent filling custom fields)
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__agent_assigned_atm_incident_raised_user_id %}
Unique Identifier of the user assigned to the ticket at the time the incident was raised (when field_name = 'Incident Type')
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__csat_group_id %}
Unique ID of the group assigned at the time the CSAT was submitted
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__legal_entity_id %}
Legal entity ID associated with the ticket, sourced from the Payroll Communication Center.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__affected_employee_contract_id %}
Contract ID of the affected employee, sourced from the Payroll Communication Center (PCC).
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__payroll_event_id %}
Payroll event ID associated with the ticket, sourced from the Payroll Communication Center (PCC).
{% enddocs %}

## Strings
{% docs int_zendesk_support_deel__tickets__long_process_sla_business_hours %}
Calculated long process SLA in business hours (converted from business days).
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__payroll_affected_employee_email %}
Email of the affected employee for the payroll event, sourced from the Payroll Communication Center (PCC).
{% enddocs %}

Via Channel & Outbound/Inbound / Entry Point
{% docs int_zendesk_support_deel__tickets__via_channel_updated %}
The channel through which the ticket was last updated.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__outbound_inbound_logic %}
Ticket categorized as outbound or inbound based on subject, tags, and channel.
{% enddocs %}

## Numerics
{% docs int_zendesk_support_deel__tickets__time_from_created_to_now_business_hours %}
Time in business hours from when the ticket was created to the current timestamp.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__time_from_created_to_now_hours %}
Time in hours from when the ticket was created to the current timestamp.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__num_days_flagged_by_falcon %}
Number of days flagged by falcon.
{% enddocs %}

## Booleans
{% docs int_zendesk_support_deel__tickets__is_submitted_by_deel %}
Indicates whether the ticket was submitted by a Deel employee.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__was_closed_in_under_1_sec %}
Indicates if the ticket was automatically closed within one second of being created, often for spam or test tickets.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__exclude_from_analytics %}
Indicates whether this ticket should be excluded from reporting and analytics.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__is_root_ticket %}
Indicates if the ticket is the original or 'root' ticket, not a follow-up or escalated ticket.
{% enddocs %}


## CSAT Details
{% docs int_zendesk_support_deel__tickets__csat_source %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__csat_agent_email %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__csat_group_category %}
Group category assigned at the time the CSAT was submitted
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__has_csat_score %}
Indicates whether the ticket has a CSAT score.
{% enddocs %}

{% docs zendesk_support_deel__satisfaction_rating__is_negative_csat %}
Field in the Zendesk Ticket that indicates if the csat is still negative or was reverted afterwards
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__is_negative_csat %}
Indicates whether the CSAT score for the ticket is negative.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__csat_group_name %}
Name of the group assigned at the time the CSAT was submitted
{% enddocs %}

## AISAT Details
{% docs int_zendesk_support_deel__tickets__total_final_aisat_score %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ticket_aisat_count %}
Description not available in the provided documentation.
{% enddocs %}

## Root Cause Details
{% docs int_zendesk_support_deel__tickets__zd_rc_0 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_0_domain %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_0_product_team %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_0_business_unit %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_0_primary_product_code %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_0_product_vertical %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_from_new_app_0 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_from_new_app_0_domain %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_from_new_app_0_product_team %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__zd_rc_from_new_app_0_product_vertical %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_3 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_3_domain %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_3_product_team %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_3_product_vertical %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_summary_1 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_itemised_1 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_contextual_category_2 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_contextual_subcategory_2 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_contextual_summary_2 %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__ds_zd_rc_contextual_top_issues_2 %}
Description not available in the provided documentation.
{% enddocs %}

## Tickets tagging for different flows
{% docs int_zendesk_support_deel__tickets__pod_max_tagged_at %}
Timestamp of most recent pod tag added
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__tagged_pod %}
Identifies the pod tagged for the ticket based on escalation and tagging logic.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__custom_fincrime_ops_case_category %}
Indicates the FinCrime Ops category assigned to the Zendesk FinCrime Ops ticket based on tags present in the `all_tags_aggregated` field.

**Mapping logic:**
  - **RFI** — Tags include `withdrawals__rfi` or `pay-out__rfis`
  - **Transaction Monitoring** — Tag includes `fincrime__transaction_monitoring`
  - **KYC** — Tags include `new_kyc_request`, `manual_kyc`, `fincrime__kyc_approval`, or `fincrime__kyc_rejection`
  - **EDD** — Tags include `fincrime__edd_1_general` or `fincrime__edd_2_general` or `fincrime__cdd_1_general` or `fincrime__cdd_2_general` 
  - **POA** — Tags include `fincrime_poa`, `fincrime__proof_of_location`, or `proof_of_location`
  - **Other** — Returned when none of the above tags are present

This field helps classify Zendesk FinCrime Ops tickets into operational categories.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__is_not_a_ticket %}
Indicates whether the record is not considered a ticket (e.g., internal system entries, test cases, or non-ticket events).
{% enddocs %}

## Admin Tags
{% docs int_zendesk_support_deel__tickets__is_org_tagged_paygroup_in_admin %}
Indicates whether the organization linked to the ticket is tagged as Paygroup in admin
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__is_org_tagged_ab_test_control_group_in_admin %}
Indicates whether the organization linked to the ticket is tagged as part of the AB test control group in admin
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__is_org_tagged_ab_test_experimental_group_in_admin %}
Indicates whether the organization linked to the ticket is tagged as part of the AB test experimental group in admin
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__org_tagged_ab_test_control_group_in_admin_at %}
The timestamp when the organization linked to the ticket was tagged as part of the AB test control group in admin
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__org_tagged_ab_test_experimental_group_in_admin_at %}
The timestamp when the organization linked to the ticket was tagged as part of the AB test experimental group in admin
{% enddocs %}

## field_history fields
{% docs int_zendesk_support_deel__tickets__deel_advance_decision %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__poa_decision %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__eor_quote_decision %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__product_area %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__request_type %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__duration_ft_pending_fintech_support %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__duration_ft_pending_internal_escalations %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__duration_ft_pending_psp %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_ever_form_name %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_group_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_group_id_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__second_group_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__last_group_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_group_category_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__last_group_category_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_group_subcategory_ever %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__top_agent_by_assigned_time_id %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__top_agent_by_open_time_id %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_solver_name %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_assigned_at %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_closed_at %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__solved_at %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__first_open_at %}
Description not available in the provided documentation.
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__escalated_ticket_last_group_ever %}
Last group of the escalated ticket
{% enddocs %}

{% docs int_zendesk_support_deel__tickets__last_group_ever_incl_escalated_ticket %}
If the ticket has an escalated ticket, then the most recent group of this escalated ticket, otherwise most recent group of this tickets
{% enddocs %}