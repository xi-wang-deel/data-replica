create table metabase_precalculations.d159_contractors_paid_tmp as
SELECT DISTINCT
        DATE_TRUNC('month',rds.invoice.created_at) month_invoice_created_at,
        p.id AS client_id,
        contract_id
    FROM rds.invoice
    left join "rds"."contract" c on c.id = rds.invoice."contract_id"
    left join "rds"."profile" p on p.id = c."client_id"
    where
        c.status in ('in_progress', 'processing_payment')
        and rds.invoice.status = 'paid'
        and rds.invoice.type IN ('PAYMENT','EOR_FIRST_PAYMENT')
        and rds.invoice.deleted_at is null
        and c.contract_type = 'eor'
    ORDER BY 1 DESC;

drop table if exists metabase_precalculations.d159_contractors_paid;
create table metabase_precalculations.d159_contractors_paid as select * from metabase_precalculations.d159_contractors_paid_tmp;
drop table metabase_precalculations.d159_contractors_paid_tmp;
