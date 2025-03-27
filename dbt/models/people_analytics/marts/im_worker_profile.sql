-- im_worker_profile
{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'information_mart',
    tags = ['people'],
    )
}}

with final as (
    select
        
    wi.worker_id,
    hr.ats_request_number,
    wi.deel_people_id,
    wi.preferred_first_name,
    wi.preferred_last_name,
    wi.full_name as preferred_name,
    wi.legal_first_name,
    wi.legal_middle_name,
    wi.legal_last_name,
    wi.work_email,
    wi.job_title,
    wi.start_date as start_date,
    COALESCE(wi.contract_country_code,wi.residence_country_code) as country,
    hr.region,
    hr.department,
    case when hr.department_top_level like '%R&D%' then 'R&D' 
    when hr.department_top_level like '%S&M%' or hr.department_top_level like '%Sales%' then 'S&M'
    else hr.department_top_level
    end as department_top_level,
    hr.department_tier_2,
    hr.department_tier_3,
    hr.finance_department,
    COALESCE( hr.actual_end_date, hr.termination_end_date) as end_date,
    hr.termination_impact,
    hr.termination_type,
    CASE 
    WHEN hr.termination_type = 'Voluntary' AND hr.termination_impact = 'Regrettable' THEN 'Voluntary Regrettable'
    WHEN hr.termination_type = 'Voluntary' AND hr.termination_impact = 'Non-regrettable' THEN 'Voluntary Non-Regrettable'
    WHEN hr.termination_type = 'Involuntary' AND hr.termination_impact = 'Regrettable' THEN 'Involuntary Regrettable'
    WHEN hr.termination_type = 'Involuntary' AND hr.termination_impact = 'Non-regrettable' THEN 'Involuntary Non-Regrettable'
    ELSE NULL -- Catches any unexpected combinations
END AS termination_category,
    hr.termination_reason,
        CASE
    WHEN wi.start_date > CURRENT_DATE() THEN 'FUTURE START'
    WHEN wi.start_date <= CURRENT_DATE() 
        AND (
            (COALESCE(hr.termination_end_date, hr.actual_end_date) IS NULL) 
            OR COALESCE(hr.termination_end_date, hr.actual_end_date) > CURRENT_DATE()
        ) THEN 'ACTIVE'
    WHEN wi.start_date = COALESCE(hr.termination_end_date, hr.actual_end_date) THEN 'NEVER_STARTED' 
    ELSE 'TERMINATED'
END AS worker_status,
    hr.department_head,
    hr.manager_preferred_name,
    hr.manager_level_2,
    hr.manager_level_3,
    
    -- Add calculated fields for analytics
    GREATEST(DATEDIFF(DAY, wi.start_date, COALESCE(hr.termination_end_date, CURRENT_DATE())), 0) AS tenure_days,
    GREATEST(DATEDIFF(MONTH, wi.start_date, COALESCE(hr.termination_end_date, CURRENT_DATE())), 0) AS tenure_months,
    CURRENT_DATE() AS data_load_date

    from {{ ref('dim_workers_source') }} as wi
        left join {{ ref('dim_deel_employees_hris_cleaned') }} as hr
            on wi.worker_id = hr.worker_id
        left join {{ ref('dim_worker_contracts_source') }} as cs
            on wi.contract_id = cs.contract_id
    where
        wi.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
        and start_date is not null
        and department_top_level is not null
)

select * from final
