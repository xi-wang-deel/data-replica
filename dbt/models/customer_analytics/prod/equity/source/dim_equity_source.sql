-- dim_equity_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    unique_key = 'equity_id',
    schema = 'ddd_equity',
    tags = ['ddd', 'ddd_source'],
  )
}}
with final as (
    select
        eq.public_id as equity_id,
        o.organization_uuid as organization_id,
        hp.hris_profile_oid as deel_people_id,
        eq.grant_name as equity_grant_name,
        eq.value as equity_grant_value,
        eq.value_currency as value_currency,
        eq.quantity as equity_grant_quantity,
        eq.grant_date as grant_date,
        eq.grant_status as grant_status,
        eq.option_expiration as expiration_date,
        eq.exercise_price as exercise_price,
        eq.exercise_price_currency as exercise_price_currency,
        eq.vesting_start_date as vesting_start_date,
        eq.vesting_length as vesting_length_months,
        eq.cliff_period as cliff_period,
        eq.tranches as months_tranches,
        eq.additional_grant_requirements_and_restrictions as additional_requirements_and_restrictions,
        eq.other_information as other_information,
        eq.source as source,
        et.name as equity_type

    from {{ ref('stg_deel_public__equities') }} as eq
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on eq.hris_profile_id = hp.hris_profile_id
        left join {{ ref('stg_deel_public__equity_types') }} as et
            on eq.equity_type_id = et.equity_type_id
        left join {{ ref('stg_deel_public__organizations') }} as o
            on eq.organization_id = o.organization_id
)

select *
from final
where organization_id is not null
