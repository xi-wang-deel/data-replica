-- stg_paid_platforms__capterra.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date as traffic_date,
        location as country_name,
        case
            when category_name is null then 'ww_acq_prosp_cpt_reviewsites_mainprofile-capterra-__all'
            when category_name = 'Benefits Administration' then 'ww_acq_prosp_cpt_reviewsites_benefitsadmin-capterra-__all'
            when category_name = 'Compensation Management' then 'ww_acq_prosp_cpt_reviewsites_compensationmgmt-capterra-__all'
            when category_name = 'Contractor Management' then 'ww_acq_prosp_cpt_reviewsites_contractormgmt-capterra-_ghic_all'
            when category_name = 'Human Resources' then 'ww_acq_prosp_cpt_reviewsites_hr-capterra-__all'
            when category_name = 'Onboarding' then 'ww_acq_prosp_cpt_reviewsites_onboarding-capterra-_hr_all'
            when category_name = 'Workforce Management' then 'ww_acq_prosp_cpt_reviewsites_workforcemgmt-capterra-__all'
            when category_name = 'Entity Management' then 'ww_acq_prosp_cpt_reviewsites_entitymgmt-capterra-_gheor_all'
            when category_name = 'HR Analytics' then 'ww_acq_prosp_cpt_reviewsites_hranalytics-capterra-__all'
            when category_name = 'Payroll' then 'ww_acq_prosp_cpt_reviewsites_payroll-capterra-_gp_all'
            when category_name = 'Remote Work' then 'ww_acq_prosp_cpt_reviewsites_remotework-capterra-__all'
            when category_name = 'Contract Management' then 'ww_acq_prosp_cpt_reviewsites_contractmgmt-capterra-__all'
            when category_name = 'Relocation' then 'ww_acq_prosp_cpt_reviewsites_relocation-capterra-_gmobil_all'
            when category_name = 'Team Management' then 'ww_acq_prosp_cpt_reviewsites_teammgmt-capterra-__all'
            when category_name = 'Meeting' then 'ww_acq_prosp_cpt_reviewsites_meeting-capterra-_hr_all'
            when category_name = 'Attendance Tracking' then 'ww_acq_prosp_cpt_reviewsites_attendancetracking-capterra-_hr_all'
            when category_name = 'Employee Engagement' then 'ww_acq_prosp_cpt_reviewsites_empengagement-capterra-_hr_all'
            when category_name = 'Org Chart' then 'ww_acq_prosp_cpt_reviewsites_orgchart-capterra-_hr_all'
        end as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        spend as cost
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'capterra') }}
)

select * from final
