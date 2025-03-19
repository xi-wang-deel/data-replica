-- em_fivetran_raw_tables_in_use.sql

{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with snowflake_raw_tables as (
    select
        lower(inf.table_schema) as schema_name,
        lower(inf.table_name) as table_name
    from {{ ref('stg_snowflake_public__information_schema') }} as inf
        inner join {{ ref('fivetran_saas_connectors') }} as conn on lower(inf.table_schema) = conn.connector_name
    where inf.db = 'RAW'
),

dbt_sources as (
    select
        sou.source_name as schema_name,
        split(sou.source_id, '.')[3]::varchar as table_name
    from {{ ref('stg_dbt_manifest_deel__sources') }} as sou
        inner join {{ ref('fivetran_saas_connectors') }} as conn on lower(sou.source_name) = conn.connector_name
    where sou.database = 'raw'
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
