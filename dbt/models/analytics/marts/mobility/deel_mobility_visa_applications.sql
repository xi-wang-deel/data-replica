-- deel_mobility_visa_applications.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'id',
    tags = ['hourly']
  )
}}

with final as (
    select
        va.id,
        va.applicant_id,
        bec.eor_contract_id,
        stg_c.contract_id,
        cs.contract_oid,
        c.company_name,
        va.status,
        va.created_at,
        va.updated_at
    from
        {{ ref("stg_deel_mobility__visa_applications") }} as va
        left join
            {{ ref("stg_deel_mobility__companies") }} as c
                on c.company_id = va.company_id
        left join
            {{ ref("stg_deel_mobility__contracts") }} as cs
                on cs.applicant_id = va.applicant_id
        left join
            {{ ref("stg_public__contract") }} as stg_c
                on stg_c.contract_oid = cs.contract_oid
        left join
            {{ ref("base_eor_contracts") }} as bec
                on bec.contract_id = stg_c.contract_id
)

select *
from final
