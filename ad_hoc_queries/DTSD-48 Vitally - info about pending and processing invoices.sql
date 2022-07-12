-- https://letsdeel.slack.com/archives/C03LEJESRH8/p1656617734683839?thread_ts=1656617584.493999&cid=C03LEJESRH8

select PROFILE_ID,
       COUNT_OUTSTANDING_INVOICES, COUNT_EOR_OUTSTANDING_INVOICES, COUNT_OUTSTANDING_INVOICES,
       count_pending_invoices, usd_amount_pending_invoices
from OUTBOUND_INTEGRATIONS.DBT_VITALLY.VITALLY_USERS
where PROFILE_ID = 364375;

select PROFILE_ID, COUNT_OUTSTANDING_INVOICES, COUNT_EOR_OUTSTANDING_INVOICES, COUNT_OUTSTANDING_INVOICES,
       count_pending_invoices, usd_amount_pending_invoices
from DEV_OUTBOUND_INTEGRATIONS.DBT_VITALLY.VITALLY_USERS
where PROFILE_ID = 364375;


select
    fi.client_profile_id as profile_id,
    fi.organization_id,
    'client' as user_type,
    count(*) as count_pending_invoices,
    round(sum(fi.amount_usd),2) as usd_amount_pending_invoices
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES fi
where
    fi.status = 'pending'
    and (fi.first_due_date::date >= current_date or fi.first_due_date is null)
    and fi.amount_usd != 0
    and fi.CLIENT_PROFILE_ID = 364375
    and fi.INVOICE_ID in (3562870, 3248856)
group by 1, 2;


select fi.INVOICE_ID, fi.STATUS, fi.FIRST_DUE_DATE, fi.LAST_DUE_DATE, fi.AMOUNT_USD, fi.CLIENT_PROFILE_ID
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES fi
where fi.INVOICE_ID in (3562870, 3248856);


select inv.INVOICE_ID, inv.AMOUNT_USD, inv.AMOUNT, inv.PAYMENT_AMOUNT, inv.CURRENCY, pc.STATUS
from ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES inv
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_INVOICES_PAYMENT_CYCLES ipc on ipc.INVOICE_ID = inv.INVOICE_ID
left join ANALYTICS.DBT_POSTGRES_RDS.FACT_PAYMENT_CYCLE pc on pc.PAYMENT_CYCLE_ID = ipc.PAYMENT_CYCLE_ID
where ipc.INVOICE_ID in (3562870, 3248856)
--where ipc.INVOICE_ID = 23477
