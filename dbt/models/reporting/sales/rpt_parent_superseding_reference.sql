-- rpt_parent_superseding_reference

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'dbc_expiries',
    unique_key = 'child',
    tags = ['daily']
) }}

with recursive prepaid_contracts as (
    select * from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
),

hierarchy as (
    -- superseding references are on an opportunity_id basis
    select distinct
        c.sync_reference as parent,
        trim(s.value) as child,
        1 as level
    from prepaid_contracts as c,
        lateral flatten(INPUT => split(c.superseding_sync_reference, ','), OUTER => true) as s
    where
        true
        and parent is not null
        and parent != coalesce(child, 'null')
),

recursive_search as (
    select
        parent,
        child,
        1 as level
    from hierarchy

    union all

    select
        hierarchy.parent,
        recursive_search.child,
        recursive_search.level + 1 as level
    from hierarchy
        inner join recursive_search on
            coalesce(hierarchy.child, 'do not match') = recursive_search.parent
            and hierarchy.parent != recursive_search.child
            and recursive_search.level <= 10 -- prevent getting stuck in loop
),

top_level as ( -- select the top level parent for each child
    select
        parent,
        coalesce(child, parent) as child,
        level
    from recursive_search
    qualify level = max(level) over (partition by coalesce(child, parent))
),

deduplication as ( -- CTE picks 1 parent contract to supersede a child
    select
        t.*,
        c.prepaid_billing_client_contract_id as parent_prepaid_billing_client_contract_id
    from top_level as t
        left join prepaid_contracts as c
            on
                t.parent = c.sync_reference
                and c.status not in ('CANCELLED')
    qualify
        1 = row_number() over (
            partition by t.child
            order by
            -- status of parent in (not_started, active, completed) are best
            -- then pick parent with minimum start date
                case
                    when c.status in ('NOT_STARTED', 'ACTIVE', 'COMPLETED') then c.start_date - interval '10 years' -- arbitrary amount to make it the least since we are sorting by asc
                    else c.start_date
                end asc,
                c.end_date desc -- if all the start dates are the same, pick max end date
        )
)

select * from deduplication
