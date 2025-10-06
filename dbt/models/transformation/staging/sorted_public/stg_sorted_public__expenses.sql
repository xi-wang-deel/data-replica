-- stg_sorted_public__expenses.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        id as expense_id,
        business_id,
        recurring_activity_id,

        -- Strings
        description,
        supplier_country_code,
        category,
        currency,

        -- Numerics
        total_amount,

        -- Timestamps
        expense_date,
        created_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced,

        -- Semi-structured data
        to_varchar(vat) as vat
        -- localized_data (not to be included for now because there is no
        -- data in this table yet and this column is a json object. Before seeing what the
        -- data looks like in there and whether we need the contents, we don't want to carry it to downstream
        -- and increase runtime.)

    from {{ source('sorted_public', 'expenses') }}
)

select *
from final
