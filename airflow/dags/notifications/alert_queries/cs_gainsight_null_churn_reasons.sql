select *
from transformation.customer_success.int_churn_reasons
where
    churned_addressable is null
    or churned_reason is null
    or churned_sub_reason is null
