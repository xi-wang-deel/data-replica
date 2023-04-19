{{ config(
    materialized = "incremental",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"],
    unique_key = "test_profile_id",
    on_schema_change = "sync_all_columns"
) }}

with cte_profile as (
    select distinct
        id as test_profile_id,
        'Email under deel.wtf' as source,
        _fivetran_synced as updated_at
    from {{ source('deel_public', 'profile') }}
    where
        email ilike '%deel.wtf%'
    {% if is_incremental() %}
        and _fivetran_synced > (select max(updated_at) from {{ this }})
    {% endif %}
)

select distinct
    a.id::number as test_profile_id,
    'Test profile provided by QA' as source,
    a._fivetran_synced as updated_at
from {{ source('google_sheets', 'test_ids_on_production') }} a
left join cte_profile b on a.id::number = b.test_profile_id
where
    a.table_name = 'profile'
    and b.test_profile_id is null
{% if is_incremental() %}
    and a._fivetran_synced > (select max(updated_at) from {{ this }})
{% endif %}

union all

select * from cte_profile

union all

select distinct
    op.profileid as test_profile_id,
    'Profile tied to test organization' as source,
    a._fivetran_synced as updated_at
from
    {{ source('google_sheets', 'test_ids_on_production') }} a
    join {{ source('deel_public', 'organizationprofiles') }} op
        on a.id::number = op.organizationid
where
    a.table_name = 'organization'
{% if is_incremental() %}
    and a._fivetran_synced > (select max(updated_at) from {{ this }})
{% endif %}
