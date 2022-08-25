-- alter table transformation.dbt_base.base_invoices
-- add column valid_from timestamp_tz;

-- update transformation.dbt_base.base_invoices b
-- set b.valid_from = i.dbt_valid_from
-- from transformation.deel_public.invoices_snapshot i
-- where
--     b.invoice_id = i.invoice_id
--     and i.dbt_valid_to is null;

-- alter table transformation.dbt_base.base_invoices
-- drop column is_first_time_parent_invoice_per_client;

-- alter table transformation.dbt_base.base_invoices
-- drop column was_ever_first_time_parent_invoice_per_client;