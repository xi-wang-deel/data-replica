-- tax_form_summaries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'unique_key',
    tags = ['daily']
    )
}}

with tax as (
    select *
    from {{ ref('stg_deel_public__tax_form_summaries') }}
),

contracts as (
    select
        t.tax_form_summary_id,
        c.value:oid::string as contract_oid,
        c.value:id::string as contract_id
    from tax as t,
    lateral flatten(input => parse_json(contracts)) as c
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.tax_form_summary_id','c.contract_oid']) }} as unique_key,
        t.tax_form_summary_id,
        t.tax_form_id,
        t.legal_entity_id,
        t.contractor_id,
        c.contract_id,
        c.contract_oid,

        -- Strings
        t.required_tax_form,
        t.status,

        -- Numerics
        t.year,
        t.yearly_tax_amount_usd,
        t.extra_amount_usd,

        -- Booleans
        t.is_1099_required,
        t.is_shielded,

        -- Timestamps
        t.created_at,
        t.updated_at

    from tax as t
    left join contracts as c
        on t.tax_form_summary_id = c.tax_form_summary_id
)

select *
from final
