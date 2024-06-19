-- zendesk_support_deel__country_tickets.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with counts as (
    select
        d.date,
        dc.zendesk_employee_country,
        count_if(ecb.eor_contract_benefit_id is not null and c.has_benefits = true and c.contract_type = 'eor')
            as count_active_eor_contracts_with_benefits
    from {{ ref('dim_date') }} as d
        left join {{ ref('int_contracts') }} as c
            on case
                when c.contract_type in ('shield_msa', 'global_payroll', 'hris_direct_employee') -- Change this including client_signed and worker_signed timesamps
                    then
                        d.date >= c.created_at
                        and (c.created_at is not null)
                else
                    greatest(c.client_signed_at, c.worker_signed_at) <= d.date  -- 'in_progress' from here onwards
                    and (c.client_signed_at is not null and c.worker_signed_at is not null) -- contract started
            end
            and c.contract_id > 0
            and ((
                c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                and c.actual_end_date is null
            )
            or (
                c.status in ('completed', 'cancelled', 'user_cancelled')
                and d.date <= c.actual_end_date
            ))
        left join {{ ref('eor_contract_snapshot') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('fact_eor_contract_benefits') }} as ecb
            on ec.eor_contract_id = ecb.eor_contract_id
        left join {{ ref('dim_country') }} as dc
            on ec.employment_country = dc.alpha_2
    where d.date <= current_date() and length(ec.employment_country) = 2
    group by 1, 2
    order by 1 desc, 2
),

tickets as (
    select
        date_trunc(day, t.created_at) as day,
        t.employee_country as custom_employee_country,
        zd.last_chat_load_root_cause,
        count(t.ticket_id) as tickets,
        count_if(
            zd.last_chat_load_root_cause ilike ('%pension%')
            and g.group_category = 'L1 Support')
            as count_l1_pension_tickets,
        count_if(
            zd.last_chat_load_root_cause ilike ('%pension%')
            and g.group_category = 'L2 Support')
            as count_l2_pension_tickets,
        count_if(
            zd.last_chat_load_root_cause ilike ('%benefit%')
            and zd.last_chat_load_root_cause not ilike ('%pension%')
            and g.group_category = 'L1 Support')
            as count_l1_health_tickets,
        count_if(
            zd.last_chat_load_root_cause ilike ('%benefit%')
            and zd.last_chat_load_root_cause not ilike ('%pension%')
            and g.group_category = 'L2 Support')
            as count_l2_health_tickets
    from {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('zendesk_support_deel__groups') }} as g
            on
                t.group_id = g.group_id
                and g.group_category in ('L1 Support', 'L2 Support')
        left join {{ ref('zendesk_support_deel__tickets_support_rate') }} as zd
            on
                t.ticket_id = zd.ticket_id
                and zd.last_chat_load_root_cause ilike ('%benefits%') -- pension / health
                and t.employee_country is not null
                and t.via_channel != 'side_conversation'
    group by 1, 2, 3
),

final as (
    select
        date_trunc(month, c.date) as month,
        c.zendesk_employee_country,
        sum(t.tickets) as tickets,
        sum(t.count_l1_pension_tickets) as count_l1_pension_tickets,
        sum(t.count_l1_health_tickets) as count_l1_health_tickets,
        sum(t.count_l2_pension_tickets) as count_l2_pension_tickets,
        sum(t.count_l2_health_tickets) as count_l2_health_tickets,
        round(avg(c.count_active_eor_contracts_with_benefits) / 30, 0) as avg_monthly_eor_contracts_w_benefits
    from counts as c
        left join tickets as t
            on
                c.date = t.day
                and c.zendesk_employee_country = t.custom_employee_country
                and t.last_chat_load_root_cause is not null
    group by 1, 2
)

select
    {{ dbt_utils.generate_surrogate_key(['zendesk_employee_country','month']) }} as country_ticket_id,
    month,
    zendesk_employee_country,
    coalesce(tickets, 0) as total_tickets,
    coalesce(count_l1_pension_tickets, 0) as count_l1_pension_tickets,
    coalesce(count_l1_health_tickets, 0) as count_l1_health_tickets,
    coalesce(count_l2_pension_tickets, 0) as count_l2_pension_tickets,
    coalesce(count_l2_health_tickets, 0) as count_l2_health_tickets,
    avg_monthly_eor_contracts_w_benefits,
    round(nullifzero(tickets) / nullifzero(avg_monthly_eor_contracts_w_benefits), 2) as support_tickets_per_contract
from final
