-- int_payout_request_changelogs_enriched

{{
  config(
    materialized = 'table',
    unique_key = 'payout_request_changelogs_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with prms as (
    select distinct
        deel_work_email as user_email,
        date_month
    from {{ ref('int_prm_cfm_countries') }}
    where manager_type in ('prm', 'prm_backup')
),

cfms as (
    select distinct
        deel_work_email as user_email,
        date_month
    from {{ ref('int_prm_cfm_countries') }}
    where manager_type in ('cfm')
),

final as (
    select
        -- IDs
        request_changelogs.payout_request_changelogs_id,
        request_changelogs.payout_request_id,
        request_changelogs.user_id,

        -- Strings
        request_changelogs.action,
        users.email as user_email,

        -- Numerics

        -- Booleans
        prms.user_email is not null as is_prm,
        cfms.user_email is not null as is_cfm,

        -- Dates

        -- Timestamps
        request_changelogs.created_at as payout_request_action_created_at,
        request_changelogs.deleted_at as payout_request_action_deleted_at

    from {{ ref('stg_deel_employment__payout_request_changelogs') }} as request_changelogs
        inner join {{ ref('stg_deel_employment__payout_requests') }} as requests
            on request_changelogs.payout_request_id = requests.payout_request_id
        left join {{ ref('stg_deel_public__users') }} as users
            on request_changelogs.user_id = users.user_id
        left join prms
            on
                users.email = prms.user_email
                and date_trunc(month, request_changelogs.created_at) = prms.date_month
        left join cfms
            on
                users.email = cfms.user_email
                and date_trunc(month, request_changelogs.created_at) = cfms.date_month
)

select *
from final
