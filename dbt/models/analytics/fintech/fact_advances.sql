{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

with repayments as (
    select
        adv.advance_id,
        sum(abs(t.amount)) as repayment_amount
    from
        {{ active_snapshot('advances_snapshot') }} adv
        left join {{ active_snapshot('transactions_snapshot') }} t
            on t.advance_id = adv.advance_id
            and t.transaction_type = 'pay_out'
    group by 1
)

select
    adv.advance_id,
    adv.contract_id,
    adv.profile_id as contractor_id,
    adv.created_at,
    adv.pending_at,
    adv.updated_at,
    adv.agreed_at,
    adv.approved_at,
    adv.settled_at,
    adv.declined_at,
    adv.status,
    case when adv.status = 'overdue' then datediff('day', to_date(adv.due_date), current_date()) > 2 end as is_overdue_for_over_2_days,
    case
        when adv.approved_at is not null and adv.pending_at is null then 'auto_approved'
        when adv.approved_at is not null and adv.pending_at is not null then 'manual_approval'
    end as approval_type,
    adv.due_date,
    adv.advance_amount,
    adv.discount_amount,
    adv.discount_rate,
    adv.purchased_amount,
    coalesce(rep.repayment_amount, 0) as repayment_amount,
    datediff('day', current_timestamp(), adv.due_date) as days_until_due,
    case
        when adv.advance_amount <= 50 then '1. 0-50'
        when adv.advance_amount <= 500 then '2. 51-500'
        when adv.advance_amount <= 1000 then '3. 501-1000'
        when adv.advance_amount <= 2500 then '4. 1001-2500'
        when adv.advance_amount <= 5000 then '5. 2501-5000'
        else '7. 5000+'
    end as advance_amount_bucket,
    case
        when datediff('day',adv.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(adv.created_at,'yyyy-mm-dd')
    end as created_date_category --Column for back-office cleanliness dashboard

from
    {{ active_snapshot('advances_snapshot') }} adv
    left join repayments rep
        on rep.advance_id = adv.advance_id
