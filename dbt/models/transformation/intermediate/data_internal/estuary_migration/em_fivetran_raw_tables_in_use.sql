-- em_fivetran_raw_tables_in_use.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}


{% set fivetran_connectors = [
'facebook_ads',
'salesforce',
'bing_ads',
'zendesk_support',
'twitter_ads',
'jira',
'sendgrid',
'hubspot',
'stripe',
'google_ads_new_api',
'stripe_usa',
'github',
'google_search_console',
'mail_db',
'outreach',
'stripe_sorted',
'salesforce_lp',
'product_postgres_lp',
'wiki',
'sorted',
'netsuite_pg',
'engage',
'oauth2',
'deelquicksync',
'gainsight_customer_success',
'looker',
'netsuite2',
'front_deel',
'netsuite_sandbox',
'stackadapt',
'zavvy',
'slack',
'itunes_connect',
'google_play',
'monday',
'zendesk_test',
'sentry',
'email_ingestor',
'email',
] %}

with snowflake_raw_tables as (
    select
        lower(table_schema) as schema_name,
        lower(table_name) as table_name
    from {{ ref('stg_snowflake_public__information_schema') }}
    where
        db = 'RAW'
        and lower(table_schema) in ({{ "'" ~ fivetran_connectors | join("', '") ~ "'" }})
),

dbt_sources as (
    select
        source_name as schema_name,
        split(source_id, '.')[3]::varchar as table_name
    from {{ ref('stg_dbt_manifest_deel__sources') }}
    where
        database = 'raw'
        and lower(source_name) in ({{ "'" ~ fivetran_connectors | join("', '") ~ "'" }})
),

joined_raw_tables_and_sources as (
    select
        srt.schema_name,
        srt.table_name,
        ds.table_name is not null as is_dbt_source
    from snowflake_raw_tables as srt
        left join dbt_sources as ds
            on
                srt.table_name = ds.table_name
                and srt.schema_name = ds.schema_name
),

stg_models as (
    select
        jrts.schema_name,
        jrts.table_name as source_name,
        count(*) as nb_potential_stg_models,
        mode(n.node_name) as stg_model_best_match
    from joined_raw_tables_and_sources as jrts
        left join {{ ref('stg_dbt_manifest_deel__nodes') }} as n
            on regexp_like(
                n.depends_on,
                concat(
                    '.*source.snowflake.', jrts.schema_name, '.', jrts.table_name,
                    '([^_A-Za-z]|$).*'
                )
            )
    group by 1, 2
),

child_dependencies as (
    select
        stg.stg_model_best_match as stg_model_name,
        count(*) as nb_direct_children
    from stg_models as stg
        inner join {{ ref('stg_dbt_manifest_deel__nodes') }} as par
            on stg.stg_model_best_match = par.node_name
        left join {{ ref('stg_dbt_manifest_deel__nodes') }} as child
            on
                child.depends_on ilike concat('%', par.node_id, '%')
                and child.resource_type not in ('test')
    where stg.stg_model_best_match is not null
    group by 1
),

final as (
    select
        jrts.schema_name as connector_name,
        jrts.table_name,
        jrts.is_dbt_source,
        sm.nb_potential_stg_models,
        sm.stg_model_best_match,
        cd.nb_direct_children
    from joined_raw_tables_and_sources as jrts
        left join stg_models as sm on jrts.table_name = sm.source_name and jrts.schema_name = sm.schema_name
        left join child_dependencies as cd on sm.stg_model_best_match = cd.stg_model_name

)

select
    {{ dbt_utils.generate_surrogate_key(['connector_name', 'table_name',]) }} as unique_key,
    connector_name,
    table_name,
    stg_model_best_match,
    nb_potential_stg_models > 1 as has_multiple_stg_models,
    nb_direct_children,
    is_dbt_source
from final
-- these two sources need to be manually added because either their source name has an identifier or because the
-- model has been deactivated (but we still want to migrate the data source)
where
    iff(
        unique_key in ('d857d991ff4413cc20077b3e7e996775', 'd86b25812b778915731db7203c658742')
        or (is_dbt_source and nb_direct_children > 0), true, false
    )
order by 2, 3
