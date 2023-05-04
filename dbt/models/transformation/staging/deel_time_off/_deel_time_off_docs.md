{% docs deel_time_off_events__time_off_event_id %}
Event table primary key
{% enddocs %}

{% docs deel_time_off_events__time_off_id %}
FK to "time_offs", the owner of this event
{% enddocs %}

{% docs deel_time_off_events__profile_id %}
'FK to "Profile", the one which this event refers to
{% enddocs %}

{% docs deel_time_off_events__policy_id %}
FK to "Policy", the one whose balance is affected by this event
{% enddocs %}

{% docs deel_time_off_events__uid %}
{% enddocs %}

{% docs deel_time_off_events__type %}
Event type that determines how this event impacts the policy balance
{% enddocs %}

{% docs deel_time_off_events__description %}
Description of event detail
{% enddocs %}

{% docs deel_time_off_events__tracking_period %}
First day of the tracking cycle
{% enddocs %}

{% docs deel_time_off_events__amount %}
The amount of tracking units this event impacts the policy balance
{% enddocs %}

{% docs deel_time_off_events__event_date %}
{% enddocs %}

{% docs deel_time_off_events__expiration_date %}
{% enddocs %}

{% docs deel_time_off_events__accrual_date %}
The date the accrual happened
{% enddocs %}

{% docs deel_time_off_events__created_at %}
Creation date for event
{% enddocs %}

{% docs deel_time_off_events__updated_at %}
Last updated at for event
{% enddocs %}


{% docs deel_time_off_profiles__id %}
{% enddocs %}

{% docs deel_time_off_profiles__hris_profile_id %}
FK to public."HrisProfile".oid
{% enddocs %}

{% docs deel_time_off_profiles__client_profile_id %}
{% enddocs %}

{% docs deel_time_off_profiles__organization_id %}
FK to public.Organizations.id
{% enddocs %}

{% docs deel_time_off_profiles__uid %}
{% enddocs %}

{% docs deel_time_off_profiles__country %}
FK to common.countries
{% enddocs %}

{% docs deel_time_off_profiles__end_date %}
employment ending date
{% enddocs %}

{% docs deel_time_off_profiles__created_at %}
{% enddocs %}

{% docs deel_time_off_profiles__updated_at %}
{% enddocs %}


{% docs deel_time_off_policies__id %}
{% enddocs %}

{% docs deel_time_off_policies__origin_policy_id %}
FK to the origin policy which provided the default values to this one
{% enddocs %}

{% docs deel_time_off_policies__policy_type_id %}
{% enddocs %}

{% docs deel_time_off_policies__organization_id %}
{% enddocs %}

{% docs deel_time_off_policies__uid %}
{% enddocs %}

{% docs deel_time_off_policies__name %}
{% enddocs %}

{% docs deel_time_off_policies__description %}
{% enddocs %}

{% docs deel_time_off_policies__tracking_cadence %}
{% enddocs %}

{% docs deel_time_off_policies__entitlement_start_type %}
{% enddocs %}

{% docs deel_time_off_policies__balance_tracking_type %}
{% enddocs %}

{% docs deel_time_off_policies__rollover_type %}
{% enddocs %}

{% docs deel_time_off_policies__tracking_unit %}
{% enddocs %}

{% docs deel_time_off_policies__entitlement_unit %}
unit of the entitlement
{% enddocs %}

{% docs deel_time_off_policies__entitlement_start_unit %}
{% enddocs %}

{% docs deel_time_off_policies__rollover_expiration_unit %}
{% enddocs %}

{% docs deel_time_off_policies__accrual_unit %}
{% enddocs %}

{% docs deel_time_off_policies__rollover_limit_unit_amount %}
{% enddocs %}

{% docs deel_time_off_policies__tracking_unit_amount %}
{% enddocs %}

{% docs deel_time_off_policies__entitlement_unit_amount %}
amount of units of the entitlement
{% enddocs %}

{% docs deel_time_off_policies__entitlement_start_unit_amount %}
{% enddocs %}

{% docs deel_time_off_policies__rollover_expiration_unit_amount %}
{% enddocs %}

{% docs deel_time_off_policies__accrual_unit_amount %}
{% enddocs %}

{% docs deel_time_off_policies__max_time_off_per_tracking %}
{% enddocs %}

{% docs deel_time_off_policies__can_team_manager_approve %}
{% enddocs %}

{% docs deel_time_off_policies__can_direct_manager_approve %}
{% enddocs %}

{% docs deel_time_off_policies__can_client_approve %}
{% enddocs %}

{% docs deel_time_off_policies__enable_pay_out_balance %}
{% enddocs %}

{% docs deel_time_off_policies__enable_bank_holidays %}
Flag for toggling bank holidays deduction from time-off usage. When enabled any bank holiday in the time-off range will subtract the usage amount
{% enddocs %}

{% docs deel_time_off_policies__zero_out_negative_balances_on_rollover %}
{% enddocs %}

{% docs deel_time_off_policies__prorate_first_accrual %}
{% enddocs %}

{% docs deel_time_off_policies__tracking_start_date %}
starting date of tracking periods when tracking_cadence is TrackingCadence.FIXED_DAY
{% enddocs %}

{% docs deel_time_off_policies__created_at %}
{% enddocs %}

{% docs deel_time_off_policies__updated_at %}
{% enddocs %}



{% docs deel_time_off_types__id %}
Primary key for table
{% enddocs %}

{% docs deel_time_off_types__policy_id %}
FK to "policies", the owner of this time-off type
{% enddocs %}

{% docs deel_time_off_types__uid %}
{% enddocs %}

{% docs deel_time_off_types__name %}
{% enddocs %}

{% docs deel_time_off_types__description %}
{% enddocs %}

{% docs deel_time_off_types__allow_half_day %}
{% enddocs %}

{% docs deel_time_off_types__allow_unpaid_time_off %}
{% enddocs %}

{% docs deel_time_off_types__require_description %}
{% enddocs %}

{% docs deel_time_off_types__require_attachment %}
Flag for toggling required attachments on time off type
{% enddocs %}

{% docs deel_time_off_types__created_at %}
{% enddocs %}

{% docs deel_time_off_types__updated_at %}
{% enddocs %}


{% docs deel_time_off_approval_rules__id %}
{% enddocs %}

{% docs deel_time_off_approval_rules__time_off_type_id %}
FK to "time-off-types", the owner of this approval rule
{% enddocs %}

{% docs deel_time_off_approval_rules__uid %}
{% enddocs %}

{% docs deel_time_off_approval_rules__description %}
{% enddocs %}

{% docs deel_time_off_approval_rules__min_tracking_unit_amount %}
{% enddocs %}

{% docs deel_time_off_approval_rules__created_at %}
{% enddocs %}

{% docs deel_time_off_approval_rules__updated_at %}
{% enddocs %}


{% docs deel_time_off_policy_type__policy_type_id %}
Primary key for policy types
{% enddocs %}

{% docs deel_time_off_policy_type__name %}
Name of policy type
{% enddocs %}

{% docs deel_time_off_policy_type__description %}
Description of policy type
{% enddocs %}

{% docs deel_time_off_policy_type__created_at %}
Date record was created
{% enddocs %}

{% docs deel_time_off_policy_type__updated_at %}
Date record was last updated
{% enddocs %}


{% docs deel_time_off_approvals__time_off_approval_id %}
Primary key for approvals
{% enddocs %}

{% docs deel_time_off_approvals__time_off_id %}
Related id for time off requests
{% enddocs %}

{% docs deel_time_off_approvals__reviewer_profile_id %}
Related profile id for reviewer of approval
{% enddocs %}

{% docs deel_time_off_approvals__approval_rule_id %}
Related id for approval rule
{% enddocs %}

{% docs deel_time_off_approvals__uid %}
Uid
{% enddocs %}

{% docs deel_time_off_approvals__status %}
Status field for approval
{% enddocs %}

{% docs deel_time_off_approvals__comment %}
Comment by user on approval
{% enddocs %}

{% docs deel_time_off_approvals__created_at %}
Date record was created
{% enddocs %}

{% docs deel_time_off_approvals__updated_at %}
Date record was last updated
{% enddocs %}








{% docs deel_time_off_time_offs__time_off_id %}
Id for each time off record in table
{% enddocs %}

{% docs deel_time_off_time_offs__time_off_type_id %}
Key to time off type table
{% enddocs %}

{% docs deel_time_off_time_offs__requester_profile_id %}
Key to profile table in time off schema for time off requestor 
{% enddocs %}

{% docs deel_time_off_time_offs__recipient_profile_id %}
Key to profile table in time off schema for time off recipient 
{% enddocs %}

{% docs deel_time_off_time_offs__description %}
{% enddocs %}

{% docs deel_time_off_time_offs__other_type_description %}
{% enddocs %}

{% docs deel_time_off_time_offs__reason %}
{% enddocs %}

{% docs deel_time_off_time_offs__status %}
Status field for time offs
{% enddocs %}

{% docs deel_time_off_time_offs__amount %}
Amount of time off requested
{% enddocs %}

{% docs deel_time_off_time_offs__is_paid %}
{% enddocs %}

{% docs deel_time_off_time_offs__start_date %}
Start date of time off
{% enddocs %}

{% docs deel_time_off_time_offs__end_date %}
End date of time off
{% enddocs %}

{% docs deel_time_off_time_offs__half_start_date %}
{% enddocs %}

{% docs deel_time_off_time_offs__half_end_date %}
{% enddocs %}

{% docs deel_time_off_time_offs__requested_at %}
Timestamp of when time off was requested by requestor
{% enddocs %}

{% docs deel_time_off_time_offs__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_time_off_time_offs__updated_at %}
Timestamp for record last update
{% enddocs %}


{% docs deel_time_off_policy_adopters__id %}
ID for each row in table
{% enddocs %}

{% docs deel_time_off_policy_adopters__policy_id %}
Key related to policies table
{% enddocs %}

{% docs deel_time_off_policy_adopters__adopter_id %}
Depending on value in adopter_type, this contains either the two digit VAT country code, 
the public.organization.id, public.hris_labels, public.“LegalEntities”, or the time_off.profiles.id 
{% enddocs %}

{% docs deel_time_off_policy_adopters__adopter_type %}
Indicator of which type of value the adopter_id field will contain. 
There are three possible values: COUNTRY, ORGANIZATION, PROFILE, LEGAL_ENTITY, LABEL.
{% enddocs %}

{% docs deel_time_off_policy_adopters__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_time_off_policy_adopters__updated_at %}
Timestamp for record last update
{% enddocs %}

{% docs deel_time_off_policy_adopters__policy_country %}
Country that policy applies to
{% enddocs %}

{% docs deel_time_off_policy_worker_types__policy_worker_type_id %}
Unique key for each row
{% enddocs %}

{% docs deel_time_off_policy_worker_types__policy_id %}
Related key to policies table
{% enddocs %}

{% docs deel_time_off_policy_worker_types__worker_type %}
String field with worker_type
{% enddocs %}

{% docs deel_time_off_policy_worker_types__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_time_off_policy_worker_types__updated_at %}
Timestamp for record last update
{% enddocs %}
