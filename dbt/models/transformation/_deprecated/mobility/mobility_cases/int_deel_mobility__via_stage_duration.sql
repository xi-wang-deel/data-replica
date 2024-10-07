-- int_deel_mobility__via_stage_duration

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    enabled = false,
    tags = ['hourly']
  )
}}

with rank_order as (
    select distinct
        id,
        status,
        rank() over (partition by id order by dbt_valid_from asc) as rank
    from {{ ref('deel_mobility__visa_immigration_assessments_snapshot') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['via.id', 'via.status']) }} as unique_key,
        via.id,
        via.status,
        min(
            case
                when rt.rank = 1 then via.created_at
                else via.dbt_valid_from
            end
        ) as valid_from,
        max(
            case
                when via.dbt_valid_to is null and via.status in ('DONE', 'INELIGIBLE', 'CANCELLED') then via.dbt_updated_at
                when via.dbt_valid_to is null and via.status != 'DONE' then current_timestamp()
                else via.dbt_valid_to
            end
        ) as clean_valid_to,
        case
            when via.status = 'DONE' then 0
            else timestampdiff(hours, valid_from, clean_valid_to)
        end as hours_to_process,
        coalesce(via.status in ('DONE', 'INELIGIBLE', 'CANCELLED'), false) as is_last_stage
    from
        {{ ref('deel_mobility__visa_immigration_assessments_snapshot') }} as via
        left join rank_order as rt
            on rt.id = via.id
            and rt.status = via.status
    group by 1,2,3
)

select *
from final
