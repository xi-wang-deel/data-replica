-- stg_paid_platforms__peoplemanagingpeople.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['google']
  )
}}

with final as (
    select
        day as traffic_date,
        case
            when listicle_name = 'Workforce Management' then 'WW_PMP_Crozdesk_Workforce'
            when listicle_name = 'Professional Employer Organization (PEO)' then 'WW_PMP_Crozdesk_PEO'
            when listicle_name = 'Payroll Management' then 'WW_PMP_Crozdesk_Payroll'
            when listicle_name = 'Human Resources (HR)' then 'WW_PMP_Crozdesk_HR'
            when listicle_name = 'HRIS' then 'WW_PMP_Crozdesk_HRIS'
            when listicle_name = 'Employer of Record (EOR)' then 'WW_PMP_Crozdesk_EOR'
            when listicle_name = 'Compensation Management' then 'WW_PMP_Crozdesk_compensation'
            when listicle_name = 'Best Workforce Planning Software for Executive Teams' then 'WW_PMP_Workforce-Planning'
            when listicle_name = 'Best Workforce Management Software' then 'WW_PMP_Workforce-Mgmt'
            when listicle_name = 'Best Professional Employer Organizations (PEO)' then 'WW_PMP_PEO'
            when listicle_name = 'Best Payroll Software For Small Businesses' then 'WW_PMP_Payroll-Small-Biz'
            when listicle_name = 'Best Payroll Services for Small Businesses' then 'WW_PMP_Payroll-Services-Small-Biz'
            when listicle_name = 'Best Payroll Companies To Modernize Your Payroll Processes' then 'WW_PMP_Payroll-Companies'
            when listicle_name = 'Best Org Chart Tools For Plotting Company Structures' then 'WW_PMP_Org-Chart'
            when listicle_name = 'Best Online Payroll Software' then 'WW_PMP_Payroll-Software'
            when listicle_name = 'Best Onboarding Software' then 'WW_PMP_Onboarding'
            when listicle_name = 'Best Meeting Management Software For Remote Teams' then 'WW_PMP_MeetingMgmt'
            when listicle_name = 'Best HRMS For Small Business' then 'WW_PMP_HRMS-Small-Biz'
            when listicle_name = 'Best HRMS For Human Resource Management' then 'WW_PMP_HRMS'
            when listicle_name = 'Best HRIS Systems For Employee Data Management' then 'WW_PMP_HRIS'
            when listicle_name = 'Best HRIS For Small Businesses To Manage HR Processes' then 'WW_PMP_HRIS-Small-Biz'
            when listicle_name = 'Best HR Software List to Boost HR Functions' then 'WW_PMP_HR-Software-mega'
            when listicle_name = 'Best HR Software For Small Business' then 'WW_PMP_HR-Software-Small-Biz'
            when listicle_name = 'Best HR Software For Payroll' then 'WW_PMP_HR-Software-Payroll'
            when listicle_name = 'Best HR Software' then 'WW_PMP_HR-Software'
            when listicle_name = 'Best HR Management Software For Core HR Tasks' then 'WW_PMP_HR-Mgmt-Core-HR'
            when listicle_name = 'Best HR Database Software for Record Keeping' then 'WW_PMP_HR-Database'
            when listicle_name = 'Best HR Analytics Software For Actionable Workforce Data' then 'WW_PMP_HR-analytics'
            when listicle_name = 'Best HCM Software Vendors' then 'WW_PMP_HCM-Vendors'
            when listicle_name = 'Best Global Payroll Solutions For Distributed Teams' then 'WW_PMP_Global-Payroll-Solution'
            when listicle_name = 'Best Free HR Software For SMBs On A Budget' then 'WW_PMP_Free-HR-SMB'
            when listicle_name = 'Best Employer of Record Services (EOR Services)' then 'WW_PMP_EOR'
            when listicle_name = 'Best Employee Management Systems' then 'WW_PMP_Employee-Mgmt'
            when listicle_name = 'Best Employee Compensation Management Software' then 'WW_PMP_Compensation-Mgmt'
            when listicle_name = 'Best Contractor Management Software For Scheduling & Paying Contractors' then 'WW_PMP_Contractor-Mgmt'
            when listicle_name = 'Best Compliance Software For HR Departments' then 'WW_PMP_Compliance-HR'
            when listicle_name = 'Best Cloud HR Software Systems for HR Teams' then 'WW_PMP_Cloud-HR'
            when listicle_name = 'Best Benefits Administration Software For Employees' then 'WW_PMP_Benefits-Admin'
            when listicle_name = 'Benefits Management' then 'WW_PMP_Crozdesk_Benefits'
            when listicle_name = '10 Best Free Payroll Software For Tight Budgets In 2023' then 'WW_PMP_Free-Payroll'
            when listicle_name = '10 Best Automated Payroll Software To Save Teams Time In 2023' then 'WW_PMP_Automated-Payroll'
        end as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        media_cost_original_ as cost
    from
        {{ source('email', 'peoplemanagingpeople') }}
)

select * from final
