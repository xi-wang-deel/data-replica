{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revops",
    tags = ["hourly", "revenue"]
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
            when (dt.name like '%Shield%'
                or dt.is_deel_shield = true
                or fc.contract_type = 'shield_msa') then 'shield'
            when fc.contract_type in
                 ('payg_milestones',
                  'milestones',
                  'ongoing_time_based',
                  'time_based',
                  'pay_as_you_go_time_based',
                  'payg_tasks') then 'contractor'
            when fc.contract_type = 'global_payroll' then 'global payroll'
            when fc.contract_type = 'other' then 'other'
            else 'other'
        end as contract_category,
        case
            when fc.contract_type = 'eor'
                and (dim_eor.eor_type = 'deel'
                    or ((dim_eor.eor_type = 'partner' or dim_eor.eor_type = 'affiliate' )
                    and (dim_eor.country = 'DE' or dim_eor.country = 'IL')))
                and fec.exclusivity_end is null then 'deel_eor'
            when fc.contract_type = 'eor'
                and (dim_eor.country != 'DE' or dim_eor.country != 'IL')
                and dim_eor.eor_type = 'partner' then 'partner_eor'
            when fc.contract_type = 'eor'
                and dim_eor.eor_type = 'affiliate'
                and (dim_eor.country != 'DE' or dim_eor.country != 'IL') then 'affiliate_eor'
            when fc.contract_type = 'eor'
                and fec.exclusivity_end is not null then 'free_eor'
            else fc.contract_type
        end as contract_type,
        fc.is_shielded,
        iff(contract_category = 'eor', fec.management_fee_usd,
            ifnull(dt.amount_flat,0)
            + ifnull(dt.amount_free,0)
            + ifnull(dt.amount_per_contract,0)
            + ifnull(dt.amount_per_equipment,0)) as total_price_per_month,
        fc.first_payment_at,
        fc.effective_date,
        fec.exclusivity_end,
        fec.first_deposit_paid_at,
        fec.actual_start_date,
        fc.status,
        dor.owner_id,
        dor.account_owner
    from
        {{ ref('fact_contracts') }} as fc
        left join {{ ref('fact_eor_contracts') }} as fec
            on fc.contract_id = fec.contract_id
        left join {{ ref('dim_team') }} as dt
            on fc.team_id = dt.team_id
        left join {{ ref('dim_organization') }}  as dor
            on fc.organization_id = dor.organization_id
        left join {{ ref('dim_salesforce_user') }} as sfdc_user
            on sfdc_user.user_id = fc.owner_id
        left join {{ ref('dim_eors') }} as dim_eor
            on fec.eor_id = dim_eor.eor_id
    where
        fc.contract_type not in ('commission', 'employee', 'unknown', 'global_payroll')
),

rev_table as (
    select
        fr.revenue_date,
        fr.contract_id,
        fr.organization_id,
        fr.invoice_id,
        fi.issued_at as invoice_date,
        fr.revenue_stream_id,
        rs.revenue_category,
        rs.revenue_stream,
        fr.revenue_in_usd
    from
        {{ ref('fact_revenues') }} as fr
        left outer join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
        left outer join {{ ref('fact_eor_revenue_grid') }} as erg
            on fr.invoice_id = erg.invoice_id
        left outer join {{ ref('fact_invoices') }} as fi
            on fr.invoice_id = fi.invoice_id
    where
        fr.revenue_stream_id in (5,28, 29, 34)
    qualify dense_rank() over (partition by fr.contract_id, rs.revenue_stream_id order by fr.revenue_date, fr.invoice_id) = 1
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
            when tc.contract_category = 'eor' then to_date( coalesce(tc.first_deposit_paid_at, tc.actual_start_date))
            else tr.revenue_date end as payment_received_date,
       case
            when tr.revenue_stream_id is null then 'EOR'
            when tr.revenue_stream_id in (28,29) then 'IC'
            when tr.revenue_stream_id = 34 then 'Premium'
            when tr.revenue_stream_id = 5 then 'Shield'
       end as product,
       case
            when tc.contract_type = 'free_eor' then 250
            when tc.contract_category = 'eor' then tc.total_price_per_month
            else tr.revenue_in_usd
       end as rev_in_usd
    from
        contracts as tc
        left join rev_table as tr
            on tc.contract_id = tr.contract_id
    where rev_in_usd != 0
)

select * from final
