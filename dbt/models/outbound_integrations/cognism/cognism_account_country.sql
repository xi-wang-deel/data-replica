-- cognism_account_country.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'cognism',
    on_schema_change = 'sync_all_columns',
    tags = ['salesforce']
) }}

--only select accounts that were enriched by Cognism
with accounts as (
    select *
    from {{ ref('stg_cognism_account') }}
    {% if is_incremental() %} --noqa
        where account_enrichment_date >= (select max(updated_at::date) from {{ this }}) --noqa
    {% endif %} --noqa
),

account_multi_country as (
    select
        account_id, count(distinct country_name) as num_locations
    from {{ ref('int_account_country_enriched') }}
    group by all
    having num_locations > 1 -- exclude accounts that only have 1 location
),

-- combine the full list of countries for the accounts to enrich
final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ac.account_id','a.cognism_id','ac.country_name']) }} as unique_id,
        ac.account_id,
        a.cognism_id,
        ac.country_name,
        current_timestamp as updated_at
    from accounts as a
        inner join account_multi_country amc
            on a.salesforce_account_id = amc.account_id
        inner join {{ ref('int_account_country_enriched') }} as ac
            on a.salesforce_account_id = ac.account_id
)

select *
from final
