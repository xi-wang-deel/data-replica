-- int_payroll_entity_activity

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with dim_date as (
    select distinct date as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

entities_with_payroll as (
    select
        payroll_legal_entity_id,
        payroll_event_id,
        payroll_event_type,
        payroll_event_type = 'PARALLEL' as is_parallel_payroll,
        experience_type,
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,
        cycle_start_date,
        cycle_end_date,
        payroll_organization_id
    from {{ ref('int_payroll_events') }}
),

entity_admin_tags as (
    select
        d.date,
        pat.legal_entity_id,
        nullif(listagg(pat.tag_name, ' - ') within group (order by pat.tag_name asc), '') as list_entity_tag_name
    from dim_date as d
        inner join {{ ref('product_admin_tags') }} as pat
            on d.date >= pat.tag_assigned_at::date
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dim_date.date', 'ewp.payroll_event_id']) }} as unique_key,
        ewp.payroll_legal_entity_id,
        ewp.payroll_event_id,
        ewp.payroll_organization_id,

        -- Strings
        ewp.payroll_event_type,
        ewp.experience_type,
        eat.list_entity_tag_name,

        -- Numerics
        -- Booleans
        ewp.is_parallel_payroll,
        ewp.is_soft_gp_enabled,
        ewp.has_embedded_payroll_enabled,

        -- Dates
        dim_date.date

        -- Timestamps

    from dim_date
        inner join entities_with_payroll as ewp
            on
                dim_date.date between ewp.cycle_start_date and ewp.cycle_end_date
        left join entity_admin_tags as eat
            on
                ewp.payroll_legal_entity_id = eat.legal_entity_id
                and dim_date.date = eat.date
)

select *
from final
