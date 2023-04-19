{{ config(
    materialized = "incremental",
    schema = "dbt_cleaning_inputs",
    tags = ["hourly", "test_prod_data"],
    unique_key = "test_org_id",
    on_schema_change = "sync_all_columns"
) }}

select distinct
    org.id as test_org_id,
    org.name as test_org_name,
    'Organization created by test profile ID' as source,
    org._fivetran_synced as updated_at
from
    {{ ref('stg_test_profiles') }} pr
    join {{ source('deel_public', 'organizations') }} org
        on org.creatorid = pr.test_profile_id
{% if is_incremental() %}
    where org._fivetran_synced > (select max(updated_at) from {{ this }})
{% endif %}

union all

select distinct
    org.id as test_org_id,
    org.name as test_org_name,
    'Organization ID' as source,
    a._fivetran_synced as updated_at
from
    {{ source('google_sheets', 'test_ids_on_production') }} a
    join {{ source('deel_public', 'organizations') }} org
        on a.id::number = org.id
where
    a.table_name = 'organization'
{% if is_incremental() %}
    and a._fivetran_synced > (select max(updated_at) from {{ this }})
{% endif %}
