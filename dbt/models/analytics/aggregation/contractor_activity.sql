{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "aggregation",
    tags = ["aggregation", "transform"]
)}}

with active_contractor_contracts as (
    select 
        d.date,
        case
            when d.date = last_day(d.date) then 1
            when d.date = current_date() - 1 then 1
            else 0
        end as is_month_last_day_or_now,
        c.contractor_id,
        count(*) as count_total_contracts_active,
        count(distinct c.client_id) as count_unique_contracts_active,
        sum(case when contract_type = 'eor' then 1 else 0 end) as count_eor_contracts_active,
        sum(case when contract_type = 'payg_milestones' then 1 else 0 end) as count_milestone_contracts_active,
        sum(case when contract_type = 'ongoing_time_based' then 1 else 0 end) as count_fixed_contracts_active,
        sum(case when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 1 else 0 end) as count_payg_contracts_active
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('public_contracts') }} c 
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.completed_at >= d.date or c.completed_at is null)  -- finished or still 'in_progress'
            and c.id > 0
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and (
                (c.contract_status in ('in_progress', 'processing_payment', 'waiting_for_client_payment'))
                or (c.contract_status in ('completed', 'cancelled', 'user_cancelled') 
                    and c.completed_at is not null)
                )
        left join {{ source('postgres_rds_public', 'profile') }} p 
            on c.contractor_id = p.id
    where 
        d.date <= current_date()
        and p.profile_type = 'contractor'
        and c.id > 0
    group by
        1,2,3
)

select * from active_contractor_contracts
