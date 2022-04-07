{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with deleted_ids as (
    select hourly_report_id
    from {{ ref('hourly_report_snapshot') }}
    where _fivetran_deleted = true
       or deleted_at is not null
),

     status_history as (
         select
a.hourly_report_id,
                a.contract_id,
                a.invoice_id,
                a.payment_cycle_id,
                a.reviewer_profile_id as reviewer_profile_id,
                a.status as current_status_name,
                cast(a.created_at as date) as created_at,
                cast(a.reviewed_at as date) as reviewed_at,
                cast(a.dbt_valid_to as date) as dbt_valid_to,
                _fivetran_deleted as _fivetran_deleted,
                deleted_at as deleted_at,
                a._fivetran_synced as current_status_at,
                lag(a.status)
                over (partition by a.hourly_report_id order by a._fivetran_synced) as previous_status_name,
                lag(a._fivetran_synced)
                over (partition by a.hourly_report_id order by a._fivetran_synced) as previous_status_at
         from {{ ref('hourly_report_snapshot') }} as a
         where
             not exists (select 1 as col from deleted_ids i where a.hourly_report_id = i.hourly_report_id)
             qualify ifnull(lag(a.status) over (partition by a.hourly_report_id order by a._fivetran_synced),
             '''') != a.status
)

select
       hist.hourly_report_id,
       hist.contract_id,
       hist.invoice_id,
       hist.payment_cycle_id,
       hist.reviewer_profile_id,
       prof.last_organization_id,
       hist.current_status_name,
       hist.created_at,
       hist.reviewed_at,
       hist.dbt_valid_to,
       hist._fivetran_deleted,
       hist.deleted_at,
       hist.current_status_at,
       hist.previous_status_name,
       hist.previous_status_at,
       team.mass_approve,
       prof.profile_type,
       case
           when hist.previous_status_name = 'pending'
           and
       hist.current_status_name = 'approved' then datediff('days',hist.previous_status_at, hist.current_status_at)
end as daydiff_pending_to_approved,
     case
         when hist.previous_status_name = 'pending'
             and hist.current_status_name = 'declined'
             then datediff('days',hist.previous_status_at, hist.current_status_at)
end as daydiff_pending_to_declined,
     count(distinct case
                        when hist.current_status_name in ('pending')
                            and invo.paid_at > pay.due_at
                            then invo.invoice_id
                    end) as count_overdue_invoices,
     count(distinct case
                        when prof.profile_type = 'client'
                            then hist.reviewer_profile_id
                    end) as count_clients,
     count(distinct hist.hourly_report_id) as total_items,
     count(distinct case
                        when hist.current_status_name in ('approved', 'processing', 'paid', 'not_payable')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as count_approved_items,
  count(distinct case
                        when hist.current_status_name in ('approved')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as approved_status_items,
     count(distinct case
                        when hist.current_status_name in ('declined')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as count_declined_items,
     count(distinct case
                        when hist.current_status_name in ('processing')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as count_processing_items,
     count(distinct case
                        when hist.current_status_name in ('paid')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as count_paid_items,
     count(distinct case
                        when hist.current_status_name in ('not_payable')
                            and hist.dbt_valid_to is null
                            then hist.hourly_report_id
                    end) as count_not_payable_items
from
    status_history as hist
    left join {{ active_snapshot('payment_cycle_snapshot') }} as pay
        on hist.payment_cycle_id = pay.payment_cycle_id
        and pay.dbt_valid_to is null
        and pay._fivetran_deleted = false
    left join {{ active_snapshot('contract_snapshot') }} as contr
        on hist.contract_id = contr.contract_id
        and contr.dbt_valid_to is null
        and contr._fivetran_deleted = false
    left join {{ active_snapshot('invoices_snapshot') }} as invo
        on hist.invoice_id = invo.invoice_id
        and invo.dbt_valid_to is null
        and invo._fivetran_deleted = false
    left join {{ active_snapshot('teams_snapshot') }} as team
        on team.team_id = contr.team_id
        and team.dbt_valid_to is null
        and team._fivetran_deleted = false
    left join {{ active_snapshot('profile_snapshot') }} as prof
        on prof.profile_id = hist.reviewer_profile_id
        and prof.dbt_valid_to is null
        and prof._fivetran_deleted = false
group by
    1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19
order by
    1,2,3
