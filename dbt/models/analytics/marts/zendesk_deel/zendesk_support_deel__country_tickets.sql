-- zendesk_support_deel__country_tickets.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with counts as (
    select
        d.date,
        dc.zendesk_employee_country,
        count_if(ecb.eor_contract_benefit_id is not null and c.has_benefits = true and c.contract_type = 'eor') as count_active_eor_contracts_with_benefits
    from {{ ref('dim_date') }} as d
        left join {{ ref('fact_contracts') }} as c
            on case when c.contract_type in ('shield_msa', 'global_payroll', 'hris_direct_employee')
                then c.created_at <= d.date
                and (c.created_at is not null)
                else greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
                and (c.client_signed_at is not null and c.contractor_signed_at is not null) -- contract started
                end
            and c.contract_id > 0
            and ((c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                and c.completed_at is null)
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                and c.completed_at >= d.date))
        left join {{ ref('eor_contract_snapshot') }} as ec
            on c.contract_id = ec.contract_id
        left join {{ ref('fact_eor_contract_benefits') }} as ecb
            on ecb.eor_contract_id = ec.eor_contract_id
        left join {{ ref('dim_country') }} as dc
            on dc.alpha_2 = ec.employment_country
    where d.date <= current_date() and length(ec.employment_country) = 2
    group by 1,2
    order by 1 desc,2
),

tickets as (
    select
        date_trunc(day,t.created_at) as day,
        t.custom_employee_country,
        count(t.ticket_id) as tickets
    from {{ ref('zendesk_support_deel__tickets') }} as t
        left join {{ ref('zd_chatloads_per_active') }} as zd
            on zd.ticket_id = t.ticket_id
            and zd.last_chat_load_root_cause ilike ('%benefits%')
            and t.custom_employee_country is not null
    group by 1,2
),

final as (
    select
        date_trunc(month, c.date) as month,
        c.zendesk_employee_country,
        sum(t.tickets) as tickets,
        round(avg(c.count_active_eor_contracts_with_benefits) / 30,0) as avg_monthly_eor_contracts_w_benefits
    from counts as c
        left join tickets as t
            on c.date = t.day
            and c.zendesk_employee_country = t.custom_employee_country
    group by 1, 2
)

select
    {{ dbt_utils.surrogate_key(['zendesk_employee_country','month']) }} as country_ticket_id,
    month,
    zendesk_employee_country,
    tickets,
    avg_monthly_eor_contracts_w_benefits,
    round(nullifzero(tickets) / nullifzero(avg_monthly_eor_contracts_w_benefits), 2) as support_tickets_per_contract
from final
order by 2 desc, 3