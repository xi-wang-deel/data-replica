with hris_demo_accounts as (
    select distinct e.account_id
    from raw.salesforce.event e
    where e.inbound_product_interest_c = 'HRIS'
        and e.is_deleted = false
)

select distinct
    a.id as account_id,
    a.account_status_c as account_status,
    case
        when replace(a.company_size_c, ' ', '') in ('0-1', '1-1', '1-10', '1to10', '2-10', '1-50', '10-15', '1-15', 'SMB') then '1. Lower SMB: 1-50'
        when replace(a.company_size_c, ' ', '') in ('11-50', '11to50', '21-50') then '1. Lower SMB: 1-50'
        when replace(a.company_size_c, ' ', '') in ('51-200', '51to200', '50-100', '51-200employess', '50-200', '100-200', '101-250', '51-100') then '2. Upper SMB: 51-200'
        when replace(a.company_size_c, ' ', '') in ('201-500', '201to500', '200-500', '251-500', '200-500', 'Medium(200-499Employees)', 'MM') then '3. Lower MM: 201-500'
        when replace(a.company_size_c, ' ', '') in ('501-1000', '500-1000', '501-1,000', '501to1000', '201-1000', '200-1000', '>850') then '4. Upper MM: 501-2000'
        when replace(a.company_size_c, ' ', '') in ('1001-5000', '1,001-5,000employees', '1,001-5,000', '1001to5000', '201-2000', '200-2000') then '4. Upper MM: 501-2000'
        when replace(a.company_size_c, ' ', '') in ('5001-10000', '5001-1000', '5,001-10,000', '5001to10000', '5001-10,000', '10,001+', '1K+', '10000+', '31K+', '10001+', '10001to100000000',
                                 '16K+', '7.5K+', 'Enterprise', '2,000-5,000', '8.5K+', '58K+', '44K+', '34K+') then '5. Ent: 2000+'
        when try_cast(replace(replace(a.company_size_c, '+', ''), ',', '') as int) between 0 and 50 then '1. Lower SMB: 1-50'
        when try_cast(replace(replace(a.company_size_c, '+', ''), ',', '') as int) between 51 and 200 then '2. Upper SMB: 51-200'
        when try_cast(replace(replace(a.company_size_c, '+', ''), ',', '') as int) between 201 and 500 then '3. Lower MM: 201-500'
        when try_cast(replace(replace(a.company_size_c, '+', ''), ',', '') as int) between 501 and 2000 then '4. Upper MM: 501-2000'
        when try_cast(replace(replace(a.company_size_c, '+', ''), ',', '') as int) > 2000 then '5. Ent: 2000+'
        else 'N/A'
    end as company_size,
    last_value(c.id) over(partition by c.email order by c.created_date) as last_contact_id,
    c.email as contact_email,
    c.first_name,
    c.last_name,
    iff(c.primary_decision_maker_c = true or c.main_contact_c = true, true, null) as is_main_poc,
    last_value(p.profile_id) over(partition by c.email order by p.created_at) as last_profile_id
from raw.salesforce.account a
left join hris_demo_accounts hdm
    on hdm.account_id = a.id
left join raw.salesforce.contact c
    on a.id = c.account_id
    and c.is_deleted = false
left join analytics.dbt_postgres_rds.dim_profile p
    on c.email = p.email
left join analytics.dbt_marketing.unsubscribe_list u
    on c.email = u.email
where a.is_deleted = false
    and hdm.account_id is null
    and c.email is not null
    and c.email not ilike '%test%'
    and c.email not ilike '%deel%'
    and c.email not ilike '%donotcontact%'
    and a.account_status_c in ('Customer', 'Former Customer')
    and u.email is null
    and c.do_not_contact_c = false
    and c.do_not_call = false
    and c.is_deleted = false
having company_size in ('1. Lower SMB: 1-50', '2. Upper SMB: 51-200')
order by a.id desc