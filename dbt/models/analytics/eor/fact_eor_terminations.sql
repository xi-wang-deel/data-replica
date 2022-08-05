{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

with assignee as (
    select
        user_id,
        email
    from {{ ref('dim_user') }}
),

addressable_terminations as (
    select distinct eor_termination_id
    from
        {{ ref('fact_eor_termination_steps') }}
    where step_0_request_data_reason = 'NO_LONGER_WISH_TO_WORK_WITH_DEEL'
)

select
    t.termination_id,
    t.end_date,
    t.severance_state,
    t.legal_fee_amount,
    t.termination_type,
    ats.eor_termination_id is not null as termination_addressable,
    t.pto_state,
    t.tags,
    t.final_invoice_type,
    t.ex_assignee_id,
    t.severance_amount,
    t.client_desired_end_date,
    t.pto_amount,
    t.eor_contract_id,
    t.legal_fee_state,
    t.requester_id,
    t.status,
    t.created_at,
    t.updated_at,
    t.deleted_at,
    a.email as ex_assignee_email

from
    {{ active_snapshot('eor_terminations_snapshot') }} t
    left join assignee a
        on a.user_id = t.ex_assignee_id
    left join addressable_terminations ats
        on ats.eor_termination_id = t.termination_id

