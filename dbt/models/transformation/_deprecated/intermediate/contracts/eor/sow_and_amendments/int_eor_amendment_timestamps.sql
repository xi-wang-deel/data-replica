{{ config(
    materialized = "table",
    unique_key = 'eor_sow_id',
    schema = "deel_public",
    tags = ['hourly', 'eor'],
    enabled = False
) }}

select
    -- IDs
    logs.eor_sow_id,

    -- Strings
    sow.amendment_type,
    actioner.email as actioner_email,
    requester.name as requester_name,
    requester.email as requester_email,

    -- Timestamps
    sow.created_at as submitted_at,

    min(iff(logs.action = 'OPENED', logs.created_at, null)) as first_opened_at,
    max(iff(logs.action = 'OPENED', logs.created_at, null)) as last_opened_at,

    min(iff(logs.action = 'SOW_TEMPLATE_OPENED', logs.created_at, null)) as first_sow_template_opened_at,
    max(iff(logs.action = 'SOW_TEMPLATE_OPENED', logs.created_at, null)) as last_sow_template_opened_at,

    min(iff(logs.action = 'SOW_TEMPLATE_CLOSED', logs.created_at, null)) as first_sow_template_closed_at,
    max(iff(logs.action = 'SOW_TEMPLATE_CLOSED', logs.created_at, null)) as last_sow_template_closed_at,

    min(iff(logs.action = 'COMPENSATION_UPDATED', logs.created_at, null)) as first_compensation_updated_at,
    max(iff(logs.action = 'COMPENSATION_UPDATED', logs.created_at, null)) as last_compensation_updated_at,

    min(iff(logs.action = 'SOW_SENT', logs.created_at, null)) as first_sow_sent_at,
    max(iff(logs.action = 'SOW_SENT', logs.created_at, null)) as last_sow_sent_at,

    max(iff(logs.action = 'SOW_SIGNED_BY_CLIENT', logs.created_at, null)) as sow_signed_by_client_at,

    max(iff(logs.action = 'SOW_SIGNED_BY_EOR', logs.created_at, null)) as sow_signed_by_eor_at,

    min(iff(logs.action = 'EA_OPENED', logs.created_at, null)) as first_ea_opened_at,
    max(iff(logs.action = 'EA_OPENED', logs.created_at, null)) as last_ea_opened_at,

    min(iff(logs.action = 'EA_SENT', logs.created_at, null)) as first_ea_sent_at,
    max(iff(logs.action = 'EA_SENT', logs.created_at, null)) as last_ea_sent_at,

    max(iff(logs.action = 'EA_SIGNED_BY_EMPLOYEE', logs.created_at, null)) as ea_signed_by_employee_at,

    max(iff(logs.action = 'EA_SIGNED_BY_EOR', logs.created_at, null)) as ea_signed_by_eor_at,

    max(iff(logs.action = 'REJECTED', logs.created_at, null)) as rejected_at,

    max(iff(logs.action = 'CANCELED', logs.created_at, null)) as cancelled_at

from
    {{ ref('stg_deel_public_eor__amendment_logs') }} as logs
    left join {{ ref('stg_deel_public_eor__eor_sow') }} as sow on logs.eor_sow_id = sow.eor_sow_id
    left join {{ ref('stg_deel_public__users') }} as actioner on sow.actioned_by = actioner.user_id
    left join {{ ref('stg_deel_public__profile') }} as requester on sow.requested_by = requester.profile_id
where sow.created_at >= '2023-05-26' --Date since when all timestamps are collected
group by 1, 2, 3, 4, 5, 6
