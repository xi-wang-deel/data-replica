{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["hourly", "revenue"],
    enabled = false
) }}

with contracts as (
    select
        fc.contract_id,
        fc.organization_id,
        dor.account_id,
        dor.account_name,
        sfdc_user.manager_name,
        sfdc_user.team,
        sfdc_user.segment,
        sfdc_user.region,
        sfdc_user.sub_region,
        case
            when fc.contract_type = 'eor' then 'eor'
            when (
                dt.name like '%Shield%'
                or dt.is_deel_shield = true
                or fc.msa_type = 'shield_msa'
            ) then 'shield'
            when
                fc.contract_type in
                (
                    'payg_milestones',
                    'milestones',
                    'ongoing_time_based',
                    'time_based',
                    'pay_as_you_go_time_based',
                    'payg_tasks'
                ) then 'contractor'
            when fc.contract_type = 'global_payroll' then 'global payroll'
            when fc.contract_type = 'other' then 'other'
            else 'other'
        end as contract_category,
        case
            when
                fc.contract_type = 'eor'
                and (
                    dim_eor.eor_type = 'deel'
                    or (
                        (dim_eor.eor_type = 'partner' or dim_eor.eor_type = 'affiliate')
                        and (dim_eor.country = 'DE' or dim_eor.country = 'IL')
                    )
                )
                and fec.exclusivity_end is null then 'deel_eor'
            when
                fc.contract_type = 'eor'
                and (dim_eor.country != 'DE' or dim_eor.country != 'IL')
                and dim_eor.eor_type = 'partner' then 'partner_eor'
            when
                fc.contract_type = 'eor'
                and dim_eor.eor_type = 'affiliate'
                and (dim_eor.country != 'DE' or dim_eor.country != 'IL') then 'affiliate_eor'
            when
                fc.contract_type = 'eor'
                and fec.exclusivity_end is not null then 'free_eor'
            else fc.contract_type
        end as contract_type,
        fc.is_shielded,
        iff(
            contract_category = 'eor', fec.management_fee_usd,
            coalesce(dt.amount_flat, 0)
            + coalesce(dt.amount_free, 0)
            + coalesce(dt.amount_per_contract, 0)
            + coalesce(dt.amount_per_equipment, 0)
        ) as total_price_per_month,
        fc.first_payment_at,
        fc.effective_date,
        fec.exclusivity_end,
        fec.first_deposit_paid_at,
        fec.actual_start_date,
        fc.status,
        dor.owner_id,
        dor.account_owner
    from
        {{ ref('int_contracts') }} as fc
        left join {{ ref('int_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('dim_team') }} as dt
            on fc.team_id = dt.team_id
        left join {{ ref('dim_organization') }} as dor
            on fc.organization_id = dor.organization_id
        left join {{ ref('salesforce_users') }} as sfdc_user
            on fc.account_owner_id = sfdc_user.user_id
        left join {{ ref('dim_eors') }} as dim_eor
            on fec.eor_id = dim_eor.eor_id
    where
        fc.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
),

modeling_rev_table_without_eor as (
    select
        fr.revenue_date,
        fr.contract_id,
        fr.organization_id,
        fr.invoice_id,
        fr.revenue_stream_id,
        rs.revenue_category,
        rs.revenue_stream,
        fr.revenue_in_usd as rev_in_usd
    from
        {{ ref('fact_revenues') }} as fr
        left outer join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
        left outer join {{ ref('base_invoices') }} as fi
            on fr.invoice_id = fi.invoice_id
    where
        fr.revenue_stream_id in (5, 28, 29, 34)

    union all

    select
        paid_at as revenue_date,
        contract_id,
        organization_id,
        invoice_id,
        '5' as revenue_stream_id,
        'Deel shield' as revenue_category,
        'deelShield' as revenue_stream,
        300 as rev_in_usd
    from {{ ref('base_invoices') }}
    where
        type = 'SHIELD_DEPOSIT'
        and status = 'paid'
),

eor_rev_table as (
    select
        to_date(coalesce(tc.first_deposit_paid_at, tc.actual_start_date)) as revenue_date,
        tc.contract_id,
        null as invoice_id,
        tc.organization_id,
        '9' as revenue_stream_id,
        'EOR' as revenue_category,
        'EorRevenue' as revenue_stream,
        case
            when tc.contract_type = 'free_eor' then coalesce(tc.total_price_per_month, 0) * .5
            when
                tc.first_deposit_paid_at is not null
                and tc.contract_type in ('partner_eor', 'affiliate_eor') then 250
            when
                tc.first_deposit_paid_at is not null
                and tc.contract_type not in ('free_eor', 'partner_eor', 'affiliate_eor') then coalesce(tc.total_price_per_month, 0)
            when tc.contract_category = 'eor' and tc.first_deposit_paid_at is null then 0
        end as rev_in_usd,
        1 as payment_rank
    from contracts as tc
    qualify dense_rank() over (partition by tc.contract_id order by revenue_date) = 1
),

rev_table_without_eor_final as (
    select
        *,
        case
            when revenue_stream_id = 5 and rev_in_usd = 0
                then null
            when revenue_stream_id = 5 and rev_in_usd > 0
                then dense_rank() over (partition by contract_id, revenue_stream_id order by revenue_date, invoice_id)
            when revenue_stream_id != 5
                then dense_rank() over (partition by contract_id, revenue_stream_id order by revenue_date, invoice_id)
            else 0
        end as payment_rank
    from
        modeling_rev_table_without_eor
),


revenues as (
    select
        revenue_date,
        contract_id,
        organization_id,
        invoice_id,
        revenue_stream_id,
        revenue_category,
        revenue_stream,
        rev_in_usd,
        payment_rank
    from rev_table_without_eor_final where payment_rank = 1

    union all

    select
        revenue_date,
        contract_id,
        organization_id,
        invoice_id,
        revenue_stream_id,
        revenue_category,
        revenue_stream,
        rev_in_usd,
        payment_rank
    from eor_rev_table where payment_rank = 1
),

final as (
    select
        tc.organization_id,
        tc.account_name,
        tc.contract_id,
        tc.account_owner,
        tc.manager_name,
        tc.team,
        tc.segment,
        tc.region,
        tc.sub_region,
        case
            when tc.contract_category = 'eor' then to_date(coalesce(tc.first_deposit_paid_at, tc.actual_start_date))
            else tr.revenue_date
        end as payment_received_date,
        case
            when tr.revenue_stream_id = 9 then 'EOR'
            when tr.revenue_stream_id in (28, 29) then 'IC'
            when tr.revenue_stream_id = 34 then 'Premium'
            when tr.revenue_stream_id = 5 then 'Shield'
        end as product,
        tr.rev_in_usd
    from
        contracts as tc
        left join revenues as tr
            on tc.contract_id = tr.contract_id
    where tr.rev_in_usd > 0
)

select * from final
