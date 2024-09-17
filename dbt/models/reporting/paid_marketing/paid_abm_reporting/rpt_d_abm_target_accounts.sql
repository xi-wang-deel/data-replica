--rpt_d_abm_target_account.sql

{{ config(
    schema = 'marketing',
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
) }}

with demandbase_abm_account as (
    select * from {{ ref('demandbase_abm_account_ids') }}
),

salesforce_accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

accounts_enriched as (
    select
        demandbase_abm_account.account_id,
        lower(salesforce_accounts.account_name) as account_name,
        demandbase_abm_account.quarter,
        max(demandbase_abm_account.is_paid_abm) as is_paid_abm,
        max(demandbase_abm_account.is_lifecycle_abm) as is_lifecycle_abm
    from demandbase_abm_account
        left join salesforce_accounts
            on demandbase_abm_account.account_id = salesforce_accounts.account_id
    where account_name is not null
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['account_name',
                                    'account_id',
                                    'quarter',
                                    'is_paid_abm',
                                    'is_lifecycle_abm'
                                    ]
                                    ) }} as unique_key,
        *
    from accounts_enriched
)

select * from final
