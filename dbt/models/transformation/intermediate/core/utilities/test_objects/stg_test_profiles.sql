-- stg_test_profiles.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly', 'test_prod_data']
) }}

with cte_profile as (
    select distinct
        id as test_profile_id,
        'Email under deel.wtf'::varchar(33) as source,
        _fivetran_synced as updated_at
    from {{ source('deel_public', 'profile') }}
    where
        email ilike '%deel.wtf%'
        -- Exclude Paygroup emails following the pattern "paygroup+<something>@deel.wtf"
        and email not ilike 'paygroup+%@deel.wtf'
        and email not ilike 'pyg_operator%@deel.wtf_no_mail'
)

select distinct
    a.id::number as test_profile_id,
    'Test profile provided by QA'::varchar(33) as source,
    a.inserted_at::timestamp_tz as updated_at
from {{ source('google_sheets_inhouse_ingestion', 'test_ids_on_production') }} as a
    left join cte_profile as b on a.id::number = b.test_profile_id
where
    a.table_name = 'profile'
    and b.test_profile_id is null

union all

select * from cte_profile
