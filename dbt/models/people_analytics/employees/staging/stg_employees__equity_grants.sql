-- stg_employees__equity_grants

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with promotions as (
    select
        -- Primary Key

        -- IDs
        try_to_decimal(worker_id) as worker_id,

        -- Strings
        grant_reason,
        'Promotion' as grant_type,

        -- Numerics
        _row,
        case
            when lower(amount_usd) in ('unknown as per casey but inline for new level', 'n/a') then null
            when amount_usd in ('people tab', 'no change') then -1
            else try_to_decimal(regexp_replace(amount_usd, 'USD|,|\\$', '')) end
            as amount_usd,

        -- Booleans
        iff(amendment_sent not in ('Yes', 'No'), null, amendment_sent)::boolean as amendment_sent,
        iff(amendment_signed not in ('Yes', 'No'), null, amendment_signed)::boolean as amendment_signed,

        -- Dates
        effective_date_vesting_commencement_date::date as effective_date_vesting_commencement_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'equity_promotions_grant') }}

),

transfers as (
    select
        -- Primary Key
        try_to_decimal(worker_id) as worker_id,
        -- IDs

        -- Strings
        grant_reason,
        'Transfer' as grant_type,

        -- Numerics
        _row,
        try_to_decimal(regexp_replace(upper(amount_usd), 'USD|,|\\$', ''))
            as amount_usd,
        -- Booleans
        iff(amendment_sent not in ('Yes', 'No'), null, amendment_sent)::boolean as amendment_sent,
        iff(amendment_signed not in ('Yes', 'No'), null, amendment_signed)::boolean as amendment_signed,
        -- Dates
        effective_date_vesting_commencement_date::date as effective_date_vesting_commencement_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'equity_transfers_grant') }}
),

final as (
    select
        worker_id,
        grant_reason,
        grant_type,
        amount_usd,
        amendment_sent,
        amendment_signed,
        effective_date_vesting_commencement_date
    from promotions

    union all

    select
        worker_id,
        grant_reason,
        grant_type,
        amount_usd,
        amendment_sent,
        amendment_signed,
        effective_date_vesting_commencement_date
    from transfers

)

select *
from final
where worker_id is not null
qualify row_number() over (partition by worker_id, grant_reason, effective_date_vesting_commencement_date order by amount_usd desc nulls last) = 1
