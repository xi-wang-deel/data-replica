/****************************************************************

@Piotr @Anthony @Leo
Invoices with missing conversion rates even after applying
Fixer day rates directly.

****************************************************************/

select
    invoice_id,
    type,
    currency,
    conversion_rate
from transformation.dbt_base.base_invoices
where conversion_rate is null
and status = 'paid'
