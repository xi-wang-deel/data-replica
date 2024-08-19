-- base_salesforce_deel__contacts.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

contacts as (
    select * from {{ ref('stg_salesforce_deel__contacts') }}
),

final as (
    select
        contacts.*,
        accounts.frontier_score,
        accounts.account_industry,
        accounts.account_name,
        accounts.account_website,
        accounts.bda_account_status
    from
        contacts
        left join accounts
            on contacts.account_id = accounts.account_id
)

select * from final
