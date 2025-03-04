-- rpt_mobility_linked_cases_groups

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    tags = ['hourly', 'mobility']
) }}

with final as (
    select
        mc.group_id,
        min(mc.created_at) as created_at,
        max(mc.created_at) as updated_at,
        count(distinct lc.case_id) as number_linked_cases,
        count(distinct case when contains(lower(dt.document_type_name), 'dependent') then lc.case_id end) as number_dependent_linked_cases,
        count(distinct pq.quote_id) as number_quotes,
        number_quotes = 1 as is_bulk_quote,
        listagg(distinct coalesce(dt.document_type_name, 'unknown'), ', ') within group (order by coalesce(dt.document_type_name, 'unknown') desc)
            as visa_types,
        listagg(distinct lc.case_type_name, ', ') within group (order by lc.case_type_name desc) as case_types
    from
        {{ ref('int_mobility_cases') }} as mc
        left join {{ ref('int_mobility_cases') }} as lc
            on mc.group_id = lc.group_id
        left join {{ ref('stg_deel_mobility__document_types') }} as dt
            on lc.document_type_id = dt.document_type_id
        left join {{ ref('int_mobility_processes') }} as p
            on lc.case_id = p.case_id
        left join {{ ref('int_mobility_process_quotes') }} as pq
            on p.process_id = pq.process_id
    where mc.has_linked_cases
    group by 1
)

select *
from final
