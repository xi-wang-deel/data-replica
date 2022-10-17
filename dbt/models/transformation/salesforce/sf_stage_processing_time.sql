{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

with inp_per_opp as (

    select OPPORTUNITY_ID,
           STAGE_NAME,
           DBT_VALID_FROM,
           DBT_VALID_TO,
           datediff('days', DBT_VALID_FROM, DBT_VALID_TO) as days_in_stage
    from   TRANSFORMATION.DBT_SALESFORCE.SF_OPPORTUNITIES_SNAPSHOT
--stages flow informed by RevOps
    where  STAGE_NAME in ('Pre-Qualification',
                         'Sales Qualified',
                         'Evaluation',
                         'Proposal / Negotiation',
                         'Proposal/Negotiation',
                         'Mutual Agreement',
                         'Onboarding'
                         )
    order by OPPORTUNITY_ID, DBT_VALID_FROM
)

select distinct
    OPPORTUNITY_ID,
    --case whens to define to total days in each stage
    case
        when stage_name = 'Pre-Qualification'
            then sum(days_in_stage)
        else null
    end as days_in_PreQualification,

    case
        when stage_name = 'Sales Qualified'
            then sum(days_in_stage)
        else null
    end as days_in_SalesQualified,

    case
        when stage_name = 'Evaluation'
            then sum(days_in_stage)
        else null
    end as days_in_Evaluation,

        case
        when stage_name in ('Proposal / Negotiation','Proposal/Negotiation')
            then sum(days_in_stage)
        else null
    end as days_in_ProposalNegotiation,

        case
        when stage_name = 'Mutual Agreement'
            then sum(days_in_stage)
        else null
    end as days_in_MutualAgreement,

    case
        when stage_name = 'Onboarding'
            then sum(days_in_stage)
        else null
    end as days_in_Onboarding ,

    --case whens to define the first date in each stage

   case
        when stage_name = 'Pre-Qualification'
            then min(DBT_VALID_FROM)
        else null
    end as date_PreQualification,

    case
        when stage_name = 'Sales Qualified'
            then min(DBT_VALID_FROM)
        else null
    end as date_SalesQualified,

    case
        when stage_name = 'Evaluation'
            then min(DBT_VALID_FROM)
        else null
    end as date_Evaluation,

    case
        when stage_name in ('Proposal / Negotiation','Proposal/Negotiation')
            then min(DBT_VALID_FROM)
        else null
    end as date_ProposalNegotiation,

    case
        when stage_name = 'Mutual Agreement'
            then min(DBT_VALID_FROM)
        else null
    end as date_MutualAgreement,

    case
        when stage_name = 'Onboarding'
            then min(DBT_VALID_FROM)
        else null
    end as date_Onboarding

from inp_per_opp
group by opportunity_id, stage_name

