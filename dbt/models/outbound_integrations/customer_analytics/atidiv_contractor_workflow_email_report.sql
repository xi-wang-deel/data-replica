-- atidiv_contractor_workflow_email_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with ids as (
    select
        hp.hris_profile_id,
        hp.hris_profile_oid as hris_profile_public_id,
        c.contract_oid,
        p.profile_id,
        p.profile_uuid as contractor_public_id,
        hp.email
    from {{ ref('stg_deel_public_stream__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public_stream__profile') }} as p
            on p.user_id = hp.user_id
        left join {{ ref('stg_deel_public__hris_profile_static') }} as hps
            on hp.hris_profile_id = hps.hris_profile_id
        left join {{ ref('stg_deel_public_stream__contract') }} as c
            on c.contract_id = hps.primary_contract_id
    where
        hp.organization_id = '226786'
        and hp.email not in ('marietta.davis+1@deel.wtf', 'nick@deel.com', 'samiksha@atidiv.com', 'faisal.khan@atidiv.com', 'ayushi@guildcap.com')
    qualify row_number() over (partition by hp.hris_profile_id order by p.profile_id desc nulls last) = 1
),

final as (
    select
        ids.hris_profile_public_id,
        ids.contractor_public_id,
        he.contract_oid as contract_oid,
        wsh.additional_info['to'][0]::string as email,
        w.name as current_step,
        e.execution_date as email_sent_at
    from {{ ref('deel_hr_hris_workflow_executions') }} as e
        left join {{ ref('deel_hr_workflows') }} as w
            on e.hris_workflow_id = w.hris_workflow_id
        left join {{ ref('stg_deel_public__hris_workflow_step_histories') }} as wsh
            on wsh.hris_workflow_history_id = e.hris_workflow_execution_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on wsh.additional_info['to'][0]::string = hp.email
        left join {{ ref('stg_deel_public__hris_employments') }} as he
            on
                hp.hris_profile_id = he.hris_profile_id
                and he.is_primary
        inner join ids
            on hp.email = ids.email
    where
        w.organization_id = 226786
        and e.status = 'SUCCESS'
        and wsh.action_type_name = 'SEND_MAIL'
        and e.hris_workflow_id in (82539, 84238, 82955, 82989, 83023, 83024, 83025, 84385, 83025, 83027, 83028, 84815, 84698, 83022)
)

select *
from final
order by hris_profile_public_id asc, email_sent_at asc
