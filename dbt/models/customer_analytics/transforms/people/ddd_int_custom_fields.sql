-- ddd_int_custom_fields.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with contract_custom_fields as (
    select
        cf.custom_field_id,
        ccf.contract_id,
        cf.name::varchar as field_name,
        ccf.value::variant as field_value
    from {{ ref('stg_deel_public_stream__customfields_live') }} as cf
        left join {{ ref('stg_deel_public_stream__contractcustomfields_live') }} as ccf
            on cf.custom_field_id = ccf.custom_field_id
    qualify row_number() over (partition by ccf.contract_id, cf.name::varchar order by ccf.created_at desc) = 1
),

hris_custom_fields as (
    select
        cf.custom_field_id,
        hpcf.hris_profile_id,
        cf.name::varchar as field_name,
        coalesce(hpcf.value, hcfv.value)::variant as field_value
    from {{ ref('stg_deel_public_stream__customfields_live') }} as cf
        left join {{ ref('stg_deel_public_stream__hris_profiles_custom_fields_live') }} as hpcf
            on cf.custom_field_id = hpcf.custom_field_id
        left join {{ ref('stg_deel_public_stream__hris_custom_field_values_live') }} as hcfv
            on hpcf.hris_custom_field_value_id = hcfv.hris_custom_field_value_id
    qualify row_number() over (partition by hpcf.hris_profile_id, cf.name::varchar order by hpcf.created_at desc) = 1
),

final as (
    select
        null as hris_profile_id,
        contract_id,
        'contract_id' as type,
        object_agg(field_name, field_value) as custom_fields
    from contract_custom_fields
    group by all

    union all

    select
        hris_profile_id,
        null as contract_id,
        'hris_profile' as type,
        object_agg(field_name, field_value) as custom_fields
    from hris_custom_fields
    group by all

)

select
    {{ dbt_utils.generate_surrogate_key(['hris_profile_id', 'contract_id']) }} as unique_key,
    *
from final
where coalesce(hris_profile_id, contract_id) is not null
