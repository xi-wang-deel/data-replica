select 
    date, 
    account_id, 
    owner_id
from {{ ref('sf_account_owner_history') }}
group by 1, 2, 3
having count(*) > 1