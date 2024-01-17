insert into transformation.deel_public.deel_public__advances_snapshot
select
    advance_id as id,
    profile_id as profileid,
    automation_rule_id as automationruleid,

    status,
    approval_required_reason as approvalrequiredreason,

    agreed_at as agreedat,
    pending_at as pendingat,
    approved_at as approvedat,
    settled_at as settledat,
    declined_at as declinedat,
    due_date as duedate,

    created_at as createdat,
    updated_at as updatedat,

    _fivetran_deleted,
    _fivetran_synced,
    dbt_scd_id,
    TO_TIMESTAMP_NTZ(dbt_updated_at) as dbt_updated_at,
    TO_TIMESTAMP_NTZ(dbt_valid_from) as dbt_valid_from,
    TO_TIMESTAMP_NTZ(dbt_valid_to) as dbt_valid_to
from transformation.deel_public.advances_snapshot
;
