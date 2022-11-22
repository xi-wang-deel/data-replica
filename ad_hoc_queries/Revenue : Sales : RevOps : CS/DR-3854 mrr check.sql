with recursive monthly_invoice as (
    select
        contract_id,
        date_trunc(month, paid_at::date) as paid_month,
        sum(amount_usd) as amount_usd,
        1 as cnt
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
    where paid_month < date_trunc(month, current_date)
    group by 1, 2

    -- Take the prev month as the current month to populate unpaid invoices
    union all
    select
        contract_id,
        date_trunc(month, current_date) as paid_month,
        amount_usd,
        cnt - 1 as cnt
    from monthly_invoice
    where
        paid_month = date_trunc(month, current_date) - interval '1 month'
        and cnt > 0
)
select
        scs.contract_id,
        i.paid_month,
        iff(sow.platform_fee_type = 'percentage', (sow.platform_fee / 100) * i.amount_usd, sow.platform_fee) as shield_fee
from
    TRANSFORMATION.DEEL_PUBLIC.shield_sows_snapshot sow
    join TRANSFORMATION.DEEL_PUBLIC.shield_msa_data_snapshot smd
        on sow.shield_msa_datum_id = smd.shield_msa_datum_id
    join TRANSFORMATION.DEEL_PUBLIC.shield_agreement_snapshot sas
        on sas.msa_contract_id = smd.contract_id
    join TRANSFORMATION.DEEL_PUBLIC.SHIELDED_CONTRACTS_SNAPSHOT scs
        on scs.shield_agreement_datum_id = sas.shield_agreement_id
    left join monthly_invoice i
        on smd.contract_id = i.contract_id
where
    sow.dbt_valid_to is null and
    smd.dbt_valid_to is null;


-- check contracts that belongs to shield MSA agreement
select smd.contract_id, count(1), count(distinct scs.CONTRACT_ID)
from TRANSFORMATION.DEEL_PUBLIC.shield_msa_data_snapshot smd
join TRANSFORMATION.DEEL_PUBLIC.shield_agreement_snapshot sas on sas.msa_contract_id = smd.contract_id
join TRANSFORMATION.DEEL_PUBLIC.SHIELDED_CONTRACTS_SNAPSHOT scs on scs.shield_agreement_datum_id = sas.shield_agreement_id
where smd.dbt_valid_to is null and smd._fivetran_deleted = false and smd.deleted_at is null
and sas.dbt_valid_to is null and sas._fivetran_deleted = false and sas.deleted_at is null
and scs.dbt_valid_to is null and scs._fivetran_deleted = false and scs.deleted_at is null
group by 1;


-- check if there are any duplicates
select CONTRACT_ID, month, FEE_TYPE, count(1)
from dev_analytics.dbt_revenue.fact_mrr mrr
group by 1,2,3
having count(1) > 1;

-- test some contracts
with recursive monthly_invoice as (
    select
        contract_id,
        date_trunc(month, paid_at::date) as paid_month,
        sum(amount_usd) as amount_usd,
        1 as cnt
    from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES
    where paid_month < date_trunc(month, current_date)
    group by 1, 2

    -- Take the prev month as the current month to populate unpaid invoices
    union all
    select
        contract_id,
        date_trunc(month, current_date) as paid_month,
        amount_usd,
        cnt - 1 as cnt
    from monthly_invoice
    where
        paid_month = date_trunc(month, current_date) - interval '1 month'
        and cnt > 0
),

final_q as (
    select
        scs.contract_id, -- real contracts (under msa agreement)
        i.paid_month,
        sow.platform_fee_type,
        sow.platform_fee,
        i.amount_usd,
        iff(sow.platform_fee_type = 'percentage', (sow.platform_fee / 100) * i.amount_usd, sow.platform_fee) as shield_fee
    from
        TRANSFORMATION.DEEL_PUBLIC.shield_sows_snapshot sow
        join TRANSFORMATION.DEEL_PUBLIC.shield_msa_data_snapshot smd
            on sow.shield_msa_datum_id = smd.shield_msa_datum_id
        join TRANSFORMATION.DEEL_PUBLIC.shield_agreement_snapshot sas
            on sas.msa_contract_id = smd.contract_id
        join TRANSFORMATION.DEEL_PUBLIC.SHIELDED_CONTRACTS_SNAPSHOT scs
            on scs.shield_agreement_datum_id = sas.shield_agreement_id
        left join monthly_invoice i
            on scs.contract_id = i.contract_id
    where
        sow.dbt_valid_to is null and sow._fivetran_deleted = false and sow.deleted_at is null
        and smd.dbt_valid_to is null and smd._fivetran_deleted = false and smd.deleted_at is null
        and sas.dbt_valid_to is null and sas._fivetran_deleted = false and sas.deleted_at is null
        and scs.dbt_valid_to is null and scs._fivetran_deleted = false and scs.deleted_at is null
)
select *
from final_q where contract_id = 312057;

------------------------------------------------------------------------------------------------------------------------------------------------
-- check unusually high mrr for a validation
select mrr.CONTRACT_ID, fc.CONTRACT_TYPE, MONTH, SERVICE_FEE, shield_fee, PRICING_AMOUNT, mrr
from dev_analytics.dbt_revenue.fact_mrr mrr
join ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_ID = mrr.CONTRACT_ID
order by mrr desc;

select *
from dev_analytics.dbt_revenue.fact_mrr mrr
where mrr.CONTRACT_ID = 266817
order by MONTH desc;

select *
from TRANSFORMATION.DBT_REVENUE.REV_SERVICE_FEES
where CONTRACT_ID = 272734;

select fr.CONTRACT_ID, fr.INVOICE_ID, fr.REVENUE_STREAM_ID, fr.REVENUE_IN_USD, fr.REVENUE_DATE
from ANALYTICS.DBT_REVENUE.FACT_REVENUES fr
where fr.CONTRACT_ID = 266817
order by REVENUE_DATE desc;

------------------------------------------------------------------------------------------------------------------------------------------------
-- check differences PROD vs DEV
select sum(PRICING_AMOUNT)
from ANALYTICS.DBT_REVENUE.FACT_MRR
where to_char(MONTH, 'YYYY-MM') = to_char(current_date(), 'YYYY-MM'); -- 7 965 946
select sum(mrr)
from dev_ANALYTICS.DBT_REVENUE.FACT_MRR
where to_char(MONTH, 'YYYY-MM') = to_char(current_date(), 'YYYY-MM'); -- 8 285 669

------------------------------------------------------------------------------------------------------------------------------------------------
-- check exact differeces
select dev.CONTRACT_ID, dev.MONTH,
       dev.service_fee, dev.shield_fee, dev.pricing_amount, dev.mrr,
       prod.service_fee, prod.shield_fee, prod.pricing_amount, prod.REVENUE_AMOUNT
from dev_analytics.dbt_revenue.fact_mrr dev
join ANALYTICS.DBT_REVENUE.FACT_MRR prod
    on prod.CONTRACT_ID = dev.CONTRACT_ID
    and prod.MONTH = dev.MONTH
    and prod.FEE_TYPE = dev.FEE_TYPE
where round(dev.mrr,4) <> round(prod.REVENUE_AMOUNT,4);

