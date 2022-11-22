-- DR-5214 https://letsdeel.slack.com/archives/C02B293UANQ/p1665540340271569
select *
from ANALYTICS.DBT_POSTGRES_RDS.DIM_ORGANIZATION org
where org.ORGANIZATION_ID = 49918;

select fa.ORGANIZATION_ID, fa.DATE, fa.SHIELD_CONTRACTS_ACTIVE, fa.SHIELD_REVENUE
from DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY fa
where fa.ORGANIZATION_ID = 49918
order by ORGANIZATION_ID, date;

-- simulate the logic of shield from organization activity
select inv.INVOICE_ID, inv.ISSUED_AT, inv.PAID_AT, inv.CONTRACT_ID, inv.STATUS, inv.TYPE, inv.AMOUNT_USD,
       fc.IS_SHIELDED, tt.IS_DEEL_SHIELD, tt.NAME,
       case
           when (tt.name like '%Deel Shield%' or tt.is_deel_shield = true) and inv.contract_id > 0 and inv.is_parent_invoice = false
               and inv.type not in ('EOR_DEPOSIT', 'SHIELD_DEPOSIT', 'REFUND_STATEMENT', 'CREDIT_NOTE')
               and inv.status in ('pending', 'preprocessing', 'processing', 'paid', 'open')
               then 1
           else 0
       end as cc
from DEV_ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
left join DEV_ANALYTICS.DBT_POSTGRES_RDS.FACT_CONTRACTS fc on fc.CONTRACT_ID = inv.CONTRACT_ID
left join DEV_ANALYTICS.DBT_POSTGRES_RDS.DIM_TEAM tt on tt.TEAM_ID = coalesce(inv.TEAM_ID, fc.TEAM_ID)
where inv.ORGANIZATION_ID = 49918
and cc = 1
order by ISSUED_AT;

-- compare prod VS dev after local changes
select prod.DATE, prod.ORGANIZATION_ID,
       prod.TOTAL_CONTRACTS_ACTIVE tot_c_prod, dev.TOTAL_CONTRACTS_ACTIVE tot_c_dev, tot_c_prod - tot_c_dev as diff1, sum(diff1) over() diff_total_c,
       prod.SHIELD_CONTRACTS_ACTIVE sh_c_prod, dev.SHIELD_CONTRACTS_ACTIVE sh_c_dev, sh_c_prod - sh_c_dev as diff2, sum(diff2) over() diff_shield_c
from ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY prod
join DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY dev on
    dev.ORGANIZATION_ID = prod.ORGANIZATION_ID
    and dev.DATE = prod.DATE
    and dev.ACCOUNT_OWNER_ID = prod.ACCOUNT_OWNER_ID
where
    (tot_c_prod <> tot_c_dev or sh_c_prod <> sh_c_dev)
    and prod.date <> '2022-10-01 00:00:00.000000000 +00:00'
order by 1;

-- compare to changes Chris shared on the channel https://letsdeel.slack.com/archives/C02B293UANQ/p1665540340271569
-- expecting contractors / revenue growth to be aligned
select uu.SALES_LEAD, dev.DATE,
       sum(SHIELD_CONTRACTS_ACTIVE) SHIELD_CONTRACTS_ACTIVE,
       sum(SHIELD_REVENUE) SHIELD_REVENUE,
       round(sum(SHIELD_REVENUE) / nullif(sum(SHIELD_CONTRACTS_ACTIVE), 0)) avg_rev
from DEV_ANALYTICS.DBT_SALES.FACT_ORGANIZATION_ACTIVITY dev
join ANALYTICS.DBT_SALES.DIM_SALESFORCE_USER uu on uu.USER_ID = dev.ACCOUNT_OWNER_ID
where uu.SALES_LEAD = 'Head of Sales, NAM'
group by 1,2
order by 1,2;


