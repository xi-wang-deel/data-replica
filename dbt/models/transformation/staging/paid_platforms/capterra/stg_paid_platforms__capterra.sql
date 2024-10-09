-- stg_paid_platforms__capterra.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with stg_capterra as (
    select
        date as traffic_date,
        location as country_name,
        case
            when category_name = 'Benefits Administration' then 'ww_acq_prosp_cpt_reviewsites_benefitsadmin-capterra-__all'
            when category_name = 'Compensation Management' then 'ww_acq_prosp_cpt_reviewsites_compensationmgmt-capterra-__all'
            when category_name = 'Contractor Management' then 'ww_acq_prosp_cpt_reviewsites_contractormgmt-capterra-_ghic_all'
            when category_name = 'Human Resources' then 'ww_acq_prosp_cpt_reviewsites_hr-capterra-__all'
            when category_name = 'Learning Management System' then 'ww_acq_prosp_cpt_reviewsites_lms-capterra-_hr-eng_all'
            when category_name = 'Onboarding' then 'ww_acq_prosp_cpt_reviewsites_onboarding-capterra-_hr_all'
            when category_name = 'Payroll' then 'ww_acq_prosp_cpt_reviewsites_payroll-capterra-_gp_all'
            when category_name = 'Remote Work' then 'ww_acq_prosp_cpt_reviewsites_remotework-capterra-__all'
            when category_name = 'Entity Management' then 'ww_acq_prosp_cpt_reviewsites_entitymgmt-capterra-_gheor_all'
            when category_name = 'Career Management' then 'ww_acq_prosp_cpt_reviewsites_careermanagement-capterra-_hr-eng_all'
            when category_name = 'Multi-Country Payroll' then 'ww_acq_prosp_cpt_reviewsites_globalpayroll-capterra-_gp_all'
            when category_name = 'Team Management' then 'ww_acq_prosp_cpt_reviewsites_teammgmt-capterra-__all'
            when category_name = 'Contract Management' then 'ww_acq_prosp_cpt_reviewsites_contractmgmt-capterra-__all'
            when category_name = 'Org Chart' then 'ww_acq_prosp_cpt_reviewsites_orgchart-capterra-_hr_all'
            when category_name = 'Workforce Management' then 'ww_acq_prosp_cpt_reviewsites_workforcemgmt-capterra-__all'
            when category_name = 'HR Analytics' then 'ww_acq_prosp_cpt_reviewsites_hranalytics-capterra-__all'
            when category_name = 'Meeting' then 'ww_acq_prosp_cpt_reviewsites_meeting-capterra-_hr_all'
            when category_name = 'Relocation' then 'ww_acq_prosp_cpt_reviewsites_relocation-capterra-_gmobil_all'
            when category_name = 'Attendance Tracking' then 'ww_acq_prosp_cpt_reviewsites_attendancetracking-capterra-_hr_all'
            when category_name = 'Employee Engagement' then 'ww_acq_prosp_cpt_reviewsites_employeeengagement-capterra-_hr-eng_all'
            when category_name = 'Performance Management' then 'ww_acq_prosp_cpt_reviewsites_perfmgmt-capterra-_hr-eng_all'
            when category_name = 'Performance Management System' then 'ww_acq_prosp_cpt_reviewsites_perfmgmt-capterra-_hr-eng_all'
            when category_name = 'PEO' then 'ww_acq_prosp_cpt_reviewsites_peosoftware-capterra-_us-peo_all'
        end as campaign_name,
        case
            when category_name = 'Benefits Administration' then 'acq__reviewsites_mainprofile-benefitsadmin-capterra_en'
            when category_name = 'Compensation Management' then 'acq__reviewsites_mainprofile-compensationmgmt-capterra_en'
            when category_name = 'Contractor Management' then 'acq_ghic_reviewsites_mainprofile-contractormgmt-capterra_en'
            when category_name = 'Human Resources' then 'acq__reviewsites_mainprofile-hr-capterra_en'
            when category_name = 'Learning Management System' then 'acq_hr-eng_reviewsites_mainprofile-lms-capterra_en'
            when category_name = 'Onboarding' then 'acq_hr_reviewsites_mainprofile-onboarding-capterra_en'
            when category_name = 'Payroll' then 'acq_gp_reviewsites_mainprofile-payroll-capterra_en'
            when category_name = 'Remote Work' then 'acq__reviewsites_mainprofile-remotework-capterra_en'
            when category_name = 'Entity Management' then 'acq_gheor_reviewsites_mainprofile-entitymgmt-capterra_en'
            when category_name = 'Career Management' then 'acq_hr-eng_reviewsites_mainprofile-careermanagement-capterra_en'
            when category_name = 'Multi-Country Payroll' then 'acq_gp_reviewsites_mainprofile-globalpayroll-capterra_en'
            when category_name = 'Team Management' then 'acq__reviewsites_mainprofile-teammgmt-capterra_en'
            when category_name = 'Contract Management' then 'acq__reviewsites_mainprofile-contractmgmt-capterra_en'
            when category_name = 'Org Chart' then 'acq_hr_reviewsites_mainprofile-orgchart-capterra_en'
            when category_name = 'Workforce Management' then 'acq__reviewsites_mainprofile-workforcemgmt-capterra_en'
            when category_name = 'HR Analytics' then 'acq__reviewsites_mainprofile-hranalytics-capterra_en'
            when category_name = 'Meeting' then 'acq_hr_reviewsites_mainprofile-meeting-capterra_en'
            when category_name = 'Relocation' then 'acq_gmobil_reviewsites_mainprofile-relocation-capterra_en'
            when category_name = 'Attendance Tracking' then 'acq_hr_reviewsites_mainprofile-attendancetracking-capterra_en'
            when category_name = 'Employee Engagement' then 'acq_hr-eng_reviewsites_mainprofile-employeeengagement-capterra_en'
            when category_name = 'Performance Management' then 'acq_hr-eng_reviewsites_mainprofile-perfmgmt-capterra_en'
            when category_name = 'Performance Management System' then 'acq_hr-eng_reviewsites_mainprofile-perfmgmt-capterra_en'
            when category_name = 'PEO' then 'acq_us-peo_reviewsites_mainprofile-peosoftware-capterra_en'
        end as ad_name,
        sum(clicks) as num_clicks,
        sum(impressions) as num_impressions,
        sum(spend) as cost
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'capterra') }}
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date',
                                    'country_name',
                                    'campaign_name',
                                    'ad_name'
                                    ]
                                      ) }} as unique_key,
        *
    from stg_capterra
)

select * from final
