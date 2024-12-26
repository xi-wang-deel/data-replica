-- int_eor_duplicate_contracts.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with contracts as (

    select *
    from {{ ref('int_contracts') }}

),

duplicate_scores as (

    select
        c_1.eor_contract_id as first_eor_contract_id,
        c_2.eor_contract_id as second_eor_contract_id,
        c_1.created_at as first_contract_created_at,
        c_2.created_at as second_contract_created_at,
        c_1.eor_signed_ea_at is not null as first_contract_is_fully_countersigned,
        c_2.eor_signed_ea_at is not null as second_contract_is_fully_countersigned,
        jarowinkler_similarity(
            regexp_replace({{ english_characters_only('c_1.worker_name') }}, '[^a-zA-Z0-9]', ''),
            regexp_replace({{ english_characters_only('c_2.worker_name') }}, '[^a-zA-Z0-9]', '')
        ) as name_similarity,
        jarowinkler_similarity(
            regexp_replace({{ english_characters_only('c_1.worker_email') }}, '[^a-zA-Z0-9]', ''),
            regexp_replace({{ english_characters_only('c_2.worker_email') }}, '[^a-zA-Z0-9]', '')
        ) as email_similarity,
        array_distinct(split(lower(c_1.worker_name), ' ')) as name_array_1,
        array_distinct(split(lower(c_2.worker_name), ' ')) as name_array_2,
        array_intersection(name_array_1, name_array_2) as common_elements
    from contracts as c_1
        inner join contracts as c_2
            on
                c_1.organization_id = c_2.organization_id
                and c_1.contract_id != c_2.contract_id
                and c_1.contract_type_main = 'eor'
                and c_2.contract_type_main = 'eor'
    where
        email_similarity = 100
        or name_similarity = 100
        or (
            abs(datediff(day, c_1.created_at, c_2.created_at)) <= 30
            and (
                (name_similarity > 85 and email_similarity > 90)
                or name_similarity > 90
                or email_similarity = 100
            )
        )
        or (array_size(common_elements) >= 2 -- At least 2 common names
            and array_size(common_elements) = least(array_size(name_array_1), array_size(name_array_2))
            and abs(array_size(name_array_1) - array_size(name_array_2)) <= 1) -- At most 1 additional name between the 2 arrays
),

duplicate_union as (

    select
        first_eor_contract_id::string as first_eor_contract_id,
        second_eor_contract_id::string as second_eor_contract_id,
        first_contract_created_at,
        second_contract_created_at,
        first_contract_is_fully_countersigned,
        second_contract_is_fully_countersigned
    from duplicate_scores

    union all

    select
        d.eor_contract_id::string as first_eor_contract_id,
        d.duplicate_original_eor_contract_id::string as second_eor_contract_id,
        c_1.created_at as first_contract_created_at,
        c_2.created_at as second_contract_created_at,
        c_1.eor_signed_ea_at is not null as first_contract_is_fully_countersigned,
        c_2.eor_signed_ea_at is not null as second_contract_is_fully_countersigned
    from {{ ref('stg_dbt_machine_learning__eor_contract_duplicates') }} as d
        inner join contracts as c_1
            on d.eor_contract_id = c_1.eor_contract_id
        inner join contracts as c_2
            on d.duplicate_original_eor_contract_id = c_2.eor_contract_id

),

edgelist as (

    select
        first_eor_contract_id::string as source,
        second_eor_contract_id::string as target
    from duplicate_union
    where (
        second_contract_created_at > first_contract_created_at
        or (first_contract_is_fully_countersigned = false and second_contract_is_fully_countersigned = true)
    )
    and not (first_contract_is_fully_countersigned = true and second_contract_is_fully_countersigned = false)
    qualify row_number() over (partition by first_eor_contract_id order by second_contract_is_fully_countersigned, second_contract_created_at) = 1

),

-- Recursive CTE to consolidate full column lineage
network_cte as (
    select
        null as source,
        a.source::string as target,
        a.source::string as path,
        a.source::string as last_node,
        1 as depth
    from edgelist as a
        left join edgelist as b
            on a.source = b.target
    where b.target is null

    union all

    select
        e.source,
        e.target,
        cte.path || ' -> ' || e.target::string as path,
        e.target::string as last_node,
        cte.depth + 1 as depth
    from network_cte as cte
        inner join edgelist as e
            on
                cte.target = e.source
                and cte.path not like '%' || e.target || ' -> %'

),

original_eor_contract_id_cte as (

    select
        f.value::string as eor_contract_id,
        n.last_node::string as duplicate_original_eor_contract_id
    from network_cte as n, lateral flatten(input => split(n.path, ' -> ')) as f
    qualify rank() over (partition by f.value order by n.depth desc) = 1

),

final as (

    select distinct
        coalesce(o.eor_contract_id::string, d.eor_contract_id::string) as eor_contract_id,
        coalesce(o.duplicate_original_eor_contract_id::string, d.duplicate_original_eor_contract_id::string) as duplicate_original_eor_contract_id,
        o.eor_contract_id is not null or d.is_or_has_duplicates = true as is_or_has_duplicates,
        (o.eor_contract_id != o.duplicate_original_eor_contract_id or d.is_original_id = false) and c.eor_signed_ea_at is null as is_duplicate
    from original_eor_contract_id_cte as o
        full outer join {{ ref('stg_dbt_machine_learning__eor_contract_duplicates') }} as d
            on o.eor_contract_id = d.eor_contract_id
        inner join contracts as c
            on coalesce(o.eor_contract_id, d.eor_contract_id) = c.eor_contract_id

)

select *
from final
