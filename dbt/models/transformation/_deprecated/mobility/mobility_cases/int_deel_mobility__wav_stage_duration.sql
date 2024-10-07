-- int_deel_mobility__wav_stage_duration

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
    from {{ ref('deel_mobility__work_authorization_verifications_snapshot') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['wav.id', 'wav.status']) }} as unique_key,
        wav.id,
        wav.status,
        min(
            case
                when rt.rank = 1 then wav.created_at
                else wav.dbt_valid_from
            end
        ) as valid_from,
        max(
            case
                when wav.dbt_valid_to is null and wav.status in ('APPROVED', 'REJECTED') then wav.dbt_updated_at
                when wav.dbt_valid_to is null and wav.status != 'APPROVED' then current_timestamp()
                else wav.dbt_valid_to
            end
        ) as clean_valid_to,
        case
            when wav.status = 'APPROVED' then 0
            else timestampdiff(hours, valid_from, clean_valid_to)
        end as hours_to_process,
        coalesce(wav.status in ('APPROVED', 'REJECTED'), false) as is_last_stage
    from
        {{ ref('deel_mobility__work_authorization_verifications_snapshot') }} as wav
        left join rank_order as rt
            on rt.id = wav.id
            and rt.status = wav.status
    group by 1,2,3
)

select *
from final
