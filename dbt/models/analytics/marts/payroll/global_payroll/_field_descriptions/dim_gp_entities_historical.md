# dim_gp_entities_historical

{% docs dim_gp_entities_historical__entity_prm %}
Profile email list of assigned PRMs at entity level
{% enddocs %}

{% docs dim_gp_entities_historical__entity_pim %}
Profile email list of assigned PIMs at entity level
{% enddocs %}

{% docs dim_gp_entities_historical__country_cfm %}
List of assigned CFMs at entity's country level
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_reason %}
Reason why entity has been deactivated
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_subreason %}
Subreason why entity has been deactivated
{% enddocs %}

{% docs dim_gp_entities_historical__deactivation_reason_additional_details %}
Custom additional details of entity deactivation
{% enddocs %}

{% docs dim_gp_entities_historical__payroll_implementation_tracker_board_id %}
Board Id at monday.com used for implementation tracker
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_cycle_action_state %}
Action state of the first regular payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_paid_at %}
The payment timestamp of the first regular payroll cycle.
For payroll cycles paid by DEEL, the timestamp is the first payout package type in the cycle, so it can be either the liability payment or the salary payment.
For payroll cycles paid by SELF (client), it is the timestamp when the client mark the cycle as paid
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_mark_completed_at %}
The payroll completion timestamp of the first regular payroll cycle
Date and time of first 'mark completed' payroll event step action for REGULAR cycles
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_payment_method %}
The payment method (DEEL or SELF) for the first regular payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_active_pg_cycle_start_date %}
The first regular cycle start date considering only active payroll groups. It is the 'first payroll cycle' in admin in 'Payroll groups details' section: 
https://admin.deel.network/organizations/53481/entities/44032/payroll
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_approved_cycle_start_date %}
The cycle start date of the first REGULAR payroll approved for each entity 
{% enddocs %}

{% docs dim_gp_entities_historical__is_deactivated_entity %}
TRUE for payroll settings deactivated
{% enddocs %}

{% docs dim_gp_entities_historical__time_to_onboard_entity_hours_raw %}
Hours between the entity creation date and the completion date of the first regular payroll cycle 
{% enddocs %}

{% docs dim_gp_entities_historical__is_payroll_entity_setting_active %}
TRUE if the payroll setting is active 
{% enddocs %}

{% docs dim_gp_entities_historical__gp_enabled_at %}
Timestamp of GP enablement date 
{% enddocs %}

{% docs dim_gp_entities_historical__legal_entity_name %}
Name of the payroll legal entity
{% enddocs %}

{% docs dim_gp_entities_historical__deactivated_at %}
The payroll setting deactivation timestamps
{% enddocs %}

{% docs dim_gp_entities_historical__funding_request_g2n_feature_enabled_at %}
Timestamp of the third party funding enablement
{% enddocs %}

{% docs dim_gp_entities_historical__is_gp_soft_churn %}
TRUE for entities with at least one approved regular cycle but no approved cycle in the previous month 
{% enddocs %}

{% docs dim_gp_entities_historical__first_gainsight_project_created_at %}
Timestamp of the first Gainsight project created for the entity
{% enddocs %}

{% docs dim_gp_entities_historical__is_first_onboarded_entity %}
TRUE for the entities first onboarded for each organization
{% enddocs %}

{% docs dim_gp_entities_historical__first_payroll_submitted_at %}
The entity first payroll submission timestamp
{% enddocs %}

{% docs dim_gp_entities_historical__is_gp_hard_churn %}
TRUE for entities with last approved cycle two months ago
{% enddocs %}

{% docs dim_gp_entities_historical__entity_created_at_adj %}
Entity creation date adjusted with gainsight data
{% enddocs %}

{% docs dim_gp_entities_historical__most_recent_approved_cycle_start_date %}
The cycle start date for the last approved cycle
{% enddocs %}

{% docs dim_gp_entities_historical__entity_setting_created_at %}
Timestamp of the entity setting
{% enddocs %}

{% docs dim_gp_entities_historical__is_payroll_entity_active %}
TRUE if the entity has a cycle running in the current date
{% enddocs %}

{% docs dim_gp_entities_historical__has_pricing_set %}
The entity has a pricing configured
{% enddocs %}

{% docs dim_gp_entities_historical__is_soft_gp_enabled %}
TRUE if the entity is SOFT GP
{% enddocs %}

{% docs dim_gp_entities_historical__has_customer_deliverable_document %}
TRUE if the entity has payroll customer deliverable documents 
{% enddocs %}

{% docs dim_gp_entities_historical__open_payroll_events %}
Number of LOCKED or OPEN cycles per entity
{% enddocs %}

{% docs dim_gp_entities_historical__has_active_payroll_events %}
TRUE if the entity has active payroll event
{% enddocs %}

{% docs dim_gp_entities_historical__first_payroll_setting_created_at %}
The entity first payroll setting creation timestamp
{% enddocs %}

{% docs dim_gp_entities_historical__time_to_onboard_entity_days %}
Days between the entity creation date and the completion date of the first regular payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__payment_method %}
Entity payment method
{% enddocs %}

{% docs dim_gp_entities_historical__first_payroll_cycle_completed_at %}
Cycle end date of the first payroll cycle per entity
{% enddocs %}

{% docs dim_gp_entities_historical__first_parallel_payroll_cycle_completed_at %}
Cycle end date of the first PARALLEL payroll cycle per entity
{% enddocs %}

{% docs dim_gp_entities_historical__payroll_legal_entity_id %}
Legal entity ID of the entity running payroll
{% enddocs %}

{% docs dim_gp_entities_historical__last_payroll_setting_created_at %}
The entity last payroll setting creation timestamp
{% enddocs %}

{% docs dim_gp_entities_historical__gp_hard_churn_date %}
Date of when the entity hard churned 
{% enddocs %}

{% docs dim_gp_entities_historical__first_parallel_payroll_approved_at %}
Entity first approval timestamp for PARALLEL cycles
{% enddocs %}

{% docs dim_gp_entities_historical__cycle_type %}
Payroll setting cycle type 
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_approved_at %}
Entity first approval timestamp for REGULAR cycles
{% enddocs %}

{% docs dim_gp_entities_historical__has_embedded_payroll_enabled %}
TRUE if the entity has USP enabled
{% enddocs %}

{% docs dim_gp_entities_historical__count_active_gp_contracts %}
Number of active gp contracts
{% enddocs %}

{% docs dim_gp_entities_historical__was_onboarded_with_existing_payroll_provider %}
TRUE if entity was onboarded with existent payroll provider
{% enddocs %}

{% docs dim_gp_entities_historical__first_parallel_payroll_submitted_at %}
Entity first payroll submission timestamp for PARALLEL cycles
{% enddocs %}

{% docs dim_gp_entities_historical__gp_soft_churn_date %}
Date of when the entity soft churned
{% enddocs %}

{% docs dim_gp_entities_historical__updated_at %}
Legal entity update timestamp 
{% enddocs %}

{% docs dim_gp_entities_historical__switched_to_deel_payment_at %}
Timestamp of when the entity switched to Deel payment method
{% enddocs %}

{% docs dim_gp_entities_historical__gp_employee_app_access_allowed_at %}
Timestamp of when the entity enabled the GP employee app access
{% enddocs %}

{% docs dim_gp_entities_historical__number_chart_account %}
Number of chart account per entity
{% enddocs %}

{% docs dim_gp_entities_historical__is_gp_customer_deliverables_enabled %}
TRUE if the entity has enabled the payroll customer deliverables documents
{% enddocs %}

{% docs dim_gp_entities_historical__has_allowed_gp_employee_app_access %}
TRUE if entity has enabled GP employee app access
{% enddocs %}

{% docs dim_gp_entities_historical__country_code %}
Entity country code
{% enddocs %}

{% docs dim_gp_entities_historical__count_cost_centers %}
Number of cost centers per entity
{% enddocs %}

{% docs dim_gp_entities_historical__icp_id %}
ICP ID of entity
{% enddocs %}

{% docs dim_gp_entities_historical__icp_name %}
ICP name of entity
{% enddocs %}

{% docs dim_gp_entities_historical__first_payroll_cycle_generated_at %}
Cycle start date of the entity first payroll cycle  
{% enddocs %}

{% docs dim_gp_entities_historical__created_at %}
Entity creation timestamp
{% enddocs %}

{% docs dim_gp_entities_historical__has_funding_request_g2n_enabled %}
TRUE if entity has funding request enabled
{% enddocs %}

{% docs dim_gp_entities_historical__count_gp_employees_in_last_approved_cycle %}
Count of GP employees in the last approved payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__gp_customer_deliverables_enabled_at %}
Timestamp of when the payroll customer deliverables documents were enabled
{% enddocs %}

{% docs dim_gp_entities_historical__first_parallel_payroll_cycle_generated_at %}
Cycle start date of the entity first PARALLEL payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__organization_id %}
Organization ID of the entity
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_cycle_completed_at %}
Cycle end date of the entity first REGULAR payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_cycle_generated_at %}
Cycle start date of the entity first REGULAR payroll cycle
{% enddocs %}

{% docs dim_gp_entities_historical__count_customer_deliverables %}
Number of payroll customer deliverables documents
{% enddocs %}

{% docs dim_gp_entities_historical__first_regular_payroll_submitted_at %}
Entity first submission date for REGULAR cycles
{% enddocs %}

{% docs dim_gp_entities_historical__pam_entity_ownership %}
The entity ownership for GP and USP entities follows the following rule since June 10th 2025:
- PRM: owns all the entity cycles after the entity's first COMPLETED REGULAR cycle
- PIM: owns the entity until the first COMPLETED REGULAR cycle

Admin link with Ownership data point following the same logic:
https://admin.deel.network/ticket-assignment-manager/gp-entities?includeDeelEntities=false
{% enddocs %}

{% docs dim_gp_entities_historical__days_since_last_submission %}
Datediff in days from the entity's most recent submission timestamp to current date
{% enddocs %}

{% docs dim_gp_entities_historical__last_payroll_submitted_at %}
The most recent submission timestamp of the entity
{% enddocs %}

{% docs dim_gp_entities_historical__last_gl_report_created_at %}
The most recent global ledger report created timestamp of the entity
{% enddocs %}

{% docs dim_gp_entities_historical__is_gl_configured_with_cost_centers %}
TRUE if the entity has global ledger configured, count chart accounts > 0 and count cost centers > 0
{% enddocs %}

{% docs dim_gp_entities_historical__is_gl_configured %}
TRUE if the entity has global ledger configured and count chart accounts > 0.
{% enddocs %}