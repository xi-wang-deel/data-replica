select 
    'eor' as entity_type,
    country,
    legalname,
    createdat,
    null as switched_to_deel_payment_at
    
from raw.DEEL_TREASURY.DEEL_LEGAL_ENTITIES
where true
    and datediff(day, createdat, current_date()) = 1

union all

-- entities for gp, where deel is the payment method
select 
    'gp - new entity' as entity_type,
    country_code,
    legal_entity_name,
    created_at,
    switched_to_deel_payment_at
    
from ANALYTICS.DBT_PAYROLL.DIM_GP_ENTITIES
where payment_method = 'DEEL'
    and datediff(day, created_at, current_date()) = 1

union all

-- entities for gp, where the entity switched from null or client to deel
select 
    'gp - updated payment method' as entity_type,
    country_code,
    legal_entity_name,
    created_at,
    switched_to_deel_payment_at

from ANALYTICS.DBT_PAYROLL.DIM_GP_ENTITIES
where payment_method = 'DEEL'
    and datediff(day, switched_to_deel_payment_at, current_date()) = 1