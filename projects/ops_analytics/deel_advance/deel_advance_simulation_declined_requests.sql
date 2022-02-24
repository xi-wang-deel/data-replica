with advances_clean as (
    select
        a.advance_id,
        a.contract_id,
        a.status,
        a.advance_amount,
        a.approval_type,
        a.pending_At,
        a.due_date,
        a.settled_at,
        a.created_at,
        case when date_trunc(day, a.settled_at) <= date_trunc(day, a.due_date)::date  then 1
             when date_trunc(day, a.settled_at) > date_trunc(day, a.due_date) or (date_trunc(day, a.settled_at) is null and current_date() > date_trunc(day, a.due_date)) then 0
        end as was_paid_on_time,

        case when date_trunc(day, a.settled_at) > date_trunc(day, a.due_date) or (date_trunc(day, a.settled_at) is null and current_date() > date_trunc(day, a.due_date))
            then datediff(day, date_trunc(day, a.due_date), coalesce(date_trunc(day, a.settled_at), current_date()))
        end as days_overdue
    from
        analytics.dbt_fintech.fact_advances a
     where a.status in ('paid','active','overdue','lost')
        and a.due_date is not null
        and was_paid_on_time is not null
        and a.created_at >= '2021-10-01'
    order by 2 desc
),

advances_clean_declined as (
    select
        a.advance_id,
        a.contract_id,
        a.status,
        a.advance_amount,
        a.approval_type,
        a.pending_At,
        a.due_date,
        a.settled_at,
        a.created_at,
        null as was_paid_on_time,

        case when date_trunc(day, a.settled_at) > date_trunc(day, a.due_date) or (date_trunc(day, a.settled_at) is null and current_date() > date_trunc(day, a.due_date))
            then datediff(day, date_trunc(day, a.due_date), coalesce(date_trunc(day, a.settled_at), current_date()))
        end as days_overdue
    from
        analytics.dbt_fintech.fact_advances a
     --where a.status in ('paid','active','overdue','lost')
     where a.status in ('declined')
        --and a.due_date is not null
        --and was_paid_on_time is not null
        and a.created_at >= '2021-10-01'
    order by 2 desc
),

previously_paid_advances as (
    select
        dt.date,
        coalesce(date_trunc(day, settled_at), current_date()) as ddate,
        contract_id,
        count(case when was_paid_on_time = 1 then 1 end) as advances_paid_on_time,
        count(case when was_paid_on_time = 0 then 1 end) as advances_paid_overdue,
        sum(advances_paid_on_time)
            over (partition by contract_id order by ddate asc rows between unbounded preceding and current row) as running_total_on_time,
        sum(advances_paid_overdue)
            over (partition by contract_id order by ddate asc rows between unbounded preceding and current row) as running_total_overdue,
        lag(ddate) over (partition by contract_id order by ddate desc) as next_ddate
    from
        analytics.dbt.dim_date dt
            left join advances_clean ac
            on coalesce(date_trunc(day, settled_at), current_date()) = dt.date
    group by 1, 2, 3
),

invoices_per_contract_over_time as (
    select
        date_trunc(day, coalesce(i.paid_at, i.updated_at)) as ddate,
        i.contract_id,
        count(case when i.paid_at <= i.first_due_date and i.status = 'paid' then 1 end) as invoices_paid_on_time,
        count(case when i.paid_at > i.first_due_date and i.status = 'paid' then 1 end) as invoices_paid_overdue,
        sum(case when i.status = 'paid' then i.amount_usd end) as invoice_paid_amount_usd,
        count(case when i.status = 'skipped' then 1 end) as invoices_skipped,
        sum(invoices_paid_on_time) over (partition by i.contract_id order by ddate asc rows between unbounded preceding and current row) as running_total_paid_on_time,
        sum(invoices_paid_overdue) over (partition by i.contract_id order by ddate asc rows between unbounded preceding and current row) as running_total_paid_overdue,
        sum(invoices_skipped) over (partition by i.contract_id order by ddate asc rows between unbounded preceding and current row) as running_total_skipped

    from analytics.dbt_postgres_rds.fact_invoices i
    left join analytics.dbt_postgres_rds.fact_contracts c on c.contract_id = i.contract_id
    where i.type = 'PAYMENT'
    and i.contract_id > 0
    group by 1,2
),

history_invoices_per_contract_over_time as (
     select
         ipc.ddate,
         ipc.contract_id,
         ipc.invoices_paid_on_time as invoices_paid_on_time,
         ipc.running_total_paid_on_time as running_total_paid_on_time,
         sum(ipc30d.invoices_paid_on_time)+sum(ipc30d.invoices_paid_overdue) as invoices_paid_l30d,
         sum(ipc30d.invoices_skipped) as invoices_skipped_l30d,
         lag(ipc.ddate) over (partition by ipc.contract_id order by ipc.ddate desc) as next_ddate



     from invoices_per_contract_over_time ipc
     left join invoices_per_contract_over_time ipc30d on ipc30d.contract_id = ipc.contract_id and dateadd(day, 30, ipc30d.ddate) >= ipc.ddate and ipc30d.ddate < ipc.ddate
     --left join invoices_per_contract_over_time ipc90d on ipc90d.contract_id = ipc.contract_id and dateadd(day, 90, ipc90d.ddate) >= ipc.ddate and ipc90d.ddate < ipc.ddate
     group by 1, 2, 3, 4
 ),

next30d_invoices_per_contract_over_time as (
     select
         ipc.ddate,
         ipc.contract_id,
         ipc.invoices_paid_on_time as invoices_paid_on_time,
         ipc.running_total_paid_on_time as running_total_paid_on_time,
         sum(ipc30d.invoices_paid_on_time)+sum(ipc30d.invoices_paid_overdue) as invoices_paid_next30d,
         sum(ipc30d.invoice_paid_amount_usd) - ipc.invoices_paid_on_time as amount_usd_invoices_paid_next30d,
         lag(ipc.ddate) over (partition by ipc.contract_id order by ipc.ddate desc) as next_ddate

     from invoices_per_contract_over_time ipc
     left join invoices_per_contract_over_time ipc30d on ipc30d.contract_id = ipc.contract_id and ipc30d.ddate >= ipc.ddate and  ipc30d.ddate <= dateadd(day, 180, ipc.ddate)
     --left join invoices_per_contract_over_time ipc90d on ipc90d.contract_id = ipc.contract_id and dateadd(day, 90, ipc90d.ddate) >= ipc.ddate and ipc90d.ddate < ipc.ddate
     group by 1, 2, 3, 4
 ),

 --select * from next30d_invoices_per_contract_over_time where contract_id = 264070;
--select * from history_invoices_per_contract_over_time where contract_id = 264070;

invoices_per_client_over_time as (
    select
        date_trunc(day, coalesce(i.paid_at, i.updated_at)) as ddate,
        c.client_profile_id,
        count(case when i.paid_at <= i.first_due_date and i.status = 'paid' then 1 end) as invoices_paid_on_time,
        count(case when i.paid_at > i.first_due_date and i.status = 'paid' then 1 end) as invoices_paid_overdue,
        count(case when i.status = 'skipped' then 1 end) as invoices_skipped,
        sum(invoices_paid_on_time) over (partition by c.client_profile_id order by ddate asc rows between unbounded preceding and current row) as running_total_paid_on_time,
        sum(invoices_paid_overdue) over (partition by c.client_profile_id order by ddate asc rows between unbounded preceding and current row) as running_total_paid_overdue,
        sum(invoices_skipped) over (partition by c.client_profile_id order by ddate asc rows between unbounded preceding and current row) as running_total_skipped

    from analytics.dbt_postgres_rds.fact_invoices i
    left join analytics.dbt_postgres_rds.fact_contracts c on c.contract_id = i.contract_id
    where i.type = 'PAYMENT'
    and i.contract_id > 0
    group by 1,2
),

--select * from invoices_per_client_over_time where client_profile_id = 257878;


history_invoices_per_client_over_time as (
     select
         ipc.ddate,
         ipc.client_profile_id,
         ipc.invoices_paid_on_time as invoices_paid_on_time,
         ipc.running_total_paid_on_time as running_total_paid_on_time,
         sum(ipc30d.invoices_paid_on_time)+sum(ipc30d.invoices_paid_overdue) as invoices_paid_l30d,
         sum(ipc30d.invoices_skipped) as invoices_skipped_l30d,
         lag(ipc.ddate) over (partition by ipc.client_profile_id order by ipc.ddate desc) as next_ddate

     from invoices_per_client_over_time ipc
     left join invoices_per_client_over_time ipc30d on ipc30d.client_profile_id = ipc.client_profile_id and dateadd(day, 30, ipc30d.ddate) >= ipc.ddate and ipc30d.ddate < ipc.ddate
     --left join invoices_per_client_over_time ipc90d on ipc90d.client_profile_id = ipc.client_profile_id and dateadd(day, 90, ipc90d.ddate) >= ipc.ddate and ipc90d.ddate < ipc.ddate
     group by 1, 2, 3, 4
 ),

 --select * from history_invoices_per_client_over_time where client_profile_id =  67456;


contract_statuses_history as (
    select
        csh.contract_id,
        c.client_profile_id,
        csh.previous_status,
        csh.status,
        csh.previous_status_updated_at,
        csh.status_updated_at,
    case when first_value(csh.status_updated_at) over(partition by csh.contract_id order by csh.status_updated_at desc rows unbounded preceding) = csh.status_updated_at then csh.status end as last_status,
    case when first_value(csh.status_updated_at) over(partition by csh.contract_id order by csh.status_updated_at desc rows unbounded preceding) = csh.status_updated_at then csh.status_updated_at end as last_status_updated_at,
    case when csh.previous_status in ('in_progress', 'processing_payment') then true
         when last_status in ('in_progress', 'processing_payment') then true
         else false
    end as is_contract_active
    from analytics.dbt_postgres_rds.fact_contract_statuses_history csh
    left join analytics.dbt_postgres_rds.fact_contracts c on c.contract_id = csh.contract_id
),

active_contracts_per_client as (
    select  d.date as date,
            csh.client_profile_id,
            csh.contract_id,
            date_trunc(day, csh.previous_status_updated_at) as previous_ddate,
            date_trunc(day, csh.status_updated_at) as ddate,
            csh.previous_status,
            csh.status,
            csh.last_status_updated_at


    from analytics.dbt.dim_date d
    left join contract_statuses_history csh on (d.date >= date_trunc(day, csh.previous_status_updated_at) and d.date < date_trunc(day, csh.status_updated_at))
    where previous_status in ('in_progress', 'processing_payment')

    union all

    select  d.date as date,
        csh.client_profile_id,
        csh.contract_id,
        date_trunc(day, csh.previous_status_updated_at) as previous_ddate,
        date_trunc(day, csh.status_updated_at) as ddate,
        csh.previous_status,
        csh.status,
        csh.last_status_updated_at

    from analytics.dbt.dim_date d
    left join contract_statuses_history csh on (d.date >= date_trunc(day, csh.status_updated_at) and d.date < current_timestamp)
    where status in ('in_progress', 'processing_payment')
    and csh.status_updated_at = csh.last_status_updated_at

),

active_contracts_per_client_aggregated as (
    select
        date,
        client_profile_id,
        count(distinct contract_id) as active_contracts_per_client
    from
        active_contracts_per_client
    group by 1, 2
),

--select * from active_contracts_per_client_aggregated where client_profile_id = 67456;

cumulative_balances as (
    with balances as (
        SELECT p.profile_type                    AS type,
               t.user_id                         AS profile_id,
               p.country                         as contractor_country,
               p.name                            as contractor_name,
               p.email                           as contractor_email,
               DATE_TRUNC('second', t.created_at) as created_time,
               t.currency,
               sum(t.amount) as agg_amount

        FROM raw.deel_public.transaction t
                 JOIN raw.deel_public.profile p on p.id = t.user_id
        WHERE t.deleted_at IS NULL
          and p.profile_type = 'contractor'
          and t.user_id >= 0
        group by 1, 2, 3, 4, 5, 6, 7
        order by 1, 2
    ),

    acumulado as (
    select
        b.*,
        sum(sum(agg_amount)) OVER (partition by profile_id, currency order by created_time) as cumulative_balance,
        lag(created_time) over (partition by profile_id, currency order by created_time desc) as next_created_time
    from balances b
    group by 1, 2, 3, 4, 5, 6, 7,8
    order by 1, 2,3,4,5,6,7
    )

    select
        profile_id,
        created_time as start_date,
        coalesce(next_created_time, current_timestamp()) as end_date,
        cumulative_balance
    from acumulado
    where currency = 'USD'

),

-- select * from contract_statuses_history
-- where contract_id = 233182 ;

-- select * from active_contracts_per_client
-- where client_profile_id = 172973;

main_dataset_approved as (
    select distinct
        a.advance_id,
        a.contract_id,
        a.status as advance_status,
        a.approval_type,
        a.pending_at,
        a.due_date,
        a.settled_at,
        a.created_at as advance_requested_at,
        c.contract_type,
        c.client_profile_id,
        a.was_paid_on_time,
        iff(a.was_paid_on_time = 1, 'approved_on_time', 'approved_overdue') as outcome,

    -- Auto approval variables
        a.advance_amount,                                                                 --less than 7500
        coalesce(csh.is_contract_active, false) as is_contract_active,                --contract = in_progress
        iff(ppa.running_total_on_time > 0, true, false) as is_any_advance_settled_on_time, -- previous advances settled on time

    -- Manual approval variables
        coalesce(client_stats.invoices_paid_l30d, 0) as invoices_paid_l30d_by_client,
        coalesce(contract_stats.invoices_skipped_l30d,0) as invoices_skipped_l90d_on_contract,
        coalesce(contract_stats.invoices_paid_l30d,0) as invoices_paid_l30d_on_contract,
        coalesce(acpc.active_contracts_per_client,0) as active_contracts_per_client,
        iff(ppa.advances_paid_overdue = 1, true, false) as is_last_advance_overdue,

    -- Other variables
        coalesce(ppa.running_total_on_time, 0) as record_of_advances_paid_on_time,
        coalesce(ppa.running_total_overdue, 0) as record_of_advances_paid_overdue,
        cb.cumulative_balance as balance_amount,
        iff(cb.cumulative_balance >= 0, true, false) as is_balance_positive,
        iff(record_of_advances_paid_on_time+record_of_advances_paid_overdue = 0, 1, 0) as is_first_time_advance

    from
        --advances_clean_declined a
        advances_clean a
            left join previously_paid_advances ppa
                on a.contract_id = ppa.contract_id and a.created_at >= ppa.ddate and a.created_at < ppa.next_ddate
            left join contract_statuses_history csh
                on csh.contract_id = a.contract_id and
                ((a.created_at >= csh.previous_status_updated_at and a.created_at < csh.status_updated_at) or
                a.created_at > csh.last_status_updated_at)
            left join analytics.dbt_postgres_rds.fact_contracts c on c.contract_id = csh.contract_id
            left join analytics.dbt_postgres_rds.dim_client on dim_client.client_id = c.client_profile_id
            left join analytics.dbt_postgres_rds.dim_contractor on dim_contractor.contractor_id = c.contractor_profile_id
            left join history_invoices_per_client_over_time client_stats on client_stats.client_profile_id = c.client_profile_id and
                (a.created_at >= client_stats.ddate and a.created_at < client_stats.next_ddate)
            left join history_invoices_per_contract_over_time contract_stats on contract_stats.contract_id = csh.contract_id and
                (a.created_at >= contract_stats.ddate and a.created_at < contract_stats.next_ddate)
            left join active_contracts_per_client_aggregated acpc on acpc.client_profile_id = c.client_profile_id and
                date_trunc(day, a.created_at) = acpc.date
            left join cumulative_balances cb on cb.profile_id = c.contractor_profile_id and
                (a.created_at >= cb.start_date and a.created_at < cb.end_date)
    where
        is_contract_active is not null
        and cumulative_balance is not null

    --and c.contractor_profile_id != c.client_profile_id
    --and dim_client.email != dim_contractor.email
    --and dim_client.name != dim_contractor.name
    order by a.created_at desc
),

main_dataset_declined as (
    select distinct
        a.advance_id,
        a.contract_id,
        a.status as advance_status,
        a.approval_type,
        a.pending_at,
        a.due_date,
        a.settled_at,
        a.created_at as advance_requested_at,
        c.contract_type,
        c.client_profile_id,
        a.was_paid_on_time,
        'declined' as outcome,

    -- Auto approval variables
        a.advance_amount,                                                                 --less than 7500
        coalesce(csh.is_contract_active, false) as is_contract_active,                --contract = in_progress
        iff(ppa.running_total_on_time > 0, true, false) as is_any_advance_settled_on_time, -- previous advances settled on time

    -- Manual approval variables
        coalesce(client_stats.invoices_paid_l30d, 0) as invoices_paid_l30d_by_client,
        coalesce(contract_stats.invoices_skipped_l30d,0) as invoices_skipped_l90d_on_contract,
        coalesce(contract_stats.invoices_paid_l30d,0) as invoices_paid_l30d_on_contract,
        coalesce(acpc.active_contracts_per_client,0) as active_contracts_per_client,
        iff(ppa.advances_paid_overdue = 1, true, false) as is_last_advance_overdue,

    -- Other variables
        coalesce(ppa.running_total_on_time, 0) as record_of_advances_paid_on_time,
        coalesce(ppa.running_total_overdue, 0) as record_of_advances_paid_overdue,
        cb.cumulative_balance as balance_amount,
        iff(cb.cumulative_balance >= 0, true, false) as is_balance_positive,
        iff(record_of_advances_paid_on_time+record_of_advances_paid_overdue = 0, 1, 0) as is_first_time_advance,
        coalesce(next_invoices.amount_usd_invoices_paid_next30d, 0) as amount_usd_invoices_paid_next30d,
        iff(a.advance_amount <= amount_usd_invoices_paid_next30d+15, true, false) as would_be_repaid_in_30d


    from
        --advances_clean_declined a
        advances_clean_declined a
            left join previously_paid_advances ppa
                on a.contract_id = ppa.contract_id and a.created_at >= ppa.ddate and a.created_at < ppa.next_ddate
            left join contract_statuses_history csh
                on csh.contract_id = a.contract_id and
                ((a.created_at >= csh.previous_status_updated_at and a.created_at < csh.status_updated_at) or
                a.created_at > csh.last_status_updated_at)
            left join analytics.dbt_postgres_rds.fact_contracts c on c.contract_id = csh.contract_id
            left join analytics.dbt_postgres_rds.dim_client on dim_client.client_id = c.client_profile_id
            left join analytics.dbt_postgres_rds.dim_contractor on dim_contractor.contractor_id = c.contractor_profile_id
            left join history_invoices_per_client_over_time client_stats on client_stats.client_profile_id = c.client_profile_id and
                (a.created_at >= client_stats.ddate and a.created_at < client_stats.next_ddate)
            left join history_invoices_per_contract_over_time contract_stats on contract_stats.contract_id = csh.contract_id and
                (a.created_at >= contract_stats.ddate and a.created_at < contract_stats.next_ddate)
            left join active_contracts_per_client_aggregated acpc on acpc.client_profile_id = c.client_profile_id and
                date_trunc(day, a.created_at) = acpc.date
            left join cumulative_balances cb on cb.profile_id = c.contractor_profile_id and
                (a.created_at >= cb.start_date and a.created_at < cb.end_date)
            left join next30d_invoices_per_contract_over_time next_invoices on next_invoices.contract_id = csh.contract_id and
                (a.created_at >= next_invoices.ddate and a.created_at < next_invoices.next_ddate)
    where
        is_contract_active is not null
        and cumulative_balance is not null

    --and c.contractor_profile_id != c.client_profile_id
    --and dim_client.email != dim_contractor.email
    --and dim_client.name != dim_contractor.name
    order by a.created_at desc
),

results as (
    -- REAL RESULTS
    select
        'Real' as calc_type,
        contract_type,
        --approval_type,
        '' as new_approval_type,
        count(*) as ct,
        sum(was_paid_on_time) / count(*) as pct_on_time
    from
        main_dataset_declined
    group by 1, 2, 3

    union all
           -- SIMULATION  5 - CONTRACTORS WITH ADVANCE RECORD
    select
        'Simulation 5' as calc_type,
        contract_type,
        --approval_type,
        case
            when
                is_contract_active = true
                and is_any_advance_settled_on_time = true
                and is_last_advance_overdue = false
                and is_balance_positive = true
            then 'auto_approval - existing advance customer'
            when
                is_contract_active = true
                and invoices_paid_l30d_by_client > 0
                and invoices_skipped_l90d_on_contract = 0
                and is_balance_positive = true
            then 'manual_approval - existing advance customer'
        else 'manual_approval - existing advance customer'
        end as new_approval_type,
        count(case when would_be_repaid_in_30d = false then 1 end) as ct,
        sum(was_paid_on_time) / count(*) as pct_on_time
    from
        main_dataset_declined
    where --contract_type = ('ongoing_time_based','pay_as_you_go_time_based')
            is_first_time_advance = false
    group by 1, 2, 3

    union all
          -- SIMULATION  5 - NEW CONTRACTORS
    select
        'Simulation 5' as calc_type,
        contract_type,
        --approval_type,

        case
            when
                contract_type = 'ongoing_time_based'
                and is_contract_active = true
                and invoices_paid_l30d_on_contract > 0
                and invoices_skipped_l90d_on_contract = 0
                and is_balance_positive = true
            then 'automated_manual_approval - new customer'
        else 'manual_approval - new customer'
        end as new_approval_type,
        count(case when would_be_repaid_in_30d = false then 1 end) as ct,
        sum(was_paid_on_time) / count(*) as pct_on_time
    from
        main_dataset_declined
    where --contract_type = ('ongoing_time_based','pay_as_you_go_time_based')
            is_first_time_advance = true
    group by 1, 2, 3

    order by 1, 3
)

select
    *
from results