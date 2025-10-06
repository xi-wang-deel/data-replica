{% from 'vars.jinja' import warehouse_, task_table, cta_table, successplan_table with context %}

{% set warehouse_ = warehouse_ | default("placeholder") %}
{% set task_table = task_table | default("placeholder") %}
{% set cta_table = cta_table | default("placeholder") %}
{% set successplan_table = successplan_table | default("placeholder") %}

use role loader;
use warehouse {{ warehouse_ }};


create table if not exists {{ cta_table }}
(
    DueDate varchar,
    RelationshipId__gr_Name varchar,
    OwnerId__gr_Name varchar,
    ModifiedById varchar,
    PriorityId varchar,
    ReasonId varchar,
    RelationshipTypeId varchar,
    OwnerId__gr_Email varchar,
    RelationshipId varchar,
    Comments varchar,
    CompanyId varchar,
    RelationshipTypeId__gr_Name varchar,
    TypeId__gr_Name varchar,
    StatusId varchar,
    PriorityId__gr_Name varchar,
    ModifiedDate varchar,
    Gsid varchar,
    StatusId__gr_Name varchar,
    EntityType varchar,
    TypeId varchar,
    IsClosed varchar,
    Name varchar,
    ReasonId__gr_Name varchar,
    CompanyId__gr_Name varchar,
    OwnerId varchar,
    run_timestamp timestamp_ltz default current_timestamp()
);

create table if not exists {{ task_table }}
(
    DueDate varchar,
    IsClosed varchar,
    ModifiedDate varchar,
    Gsid varchar,
    Name varchar,
    ClosedDate varchar,
    OwnerId__gr_Name varchar,
    StatusId__gr_Name varchar,
    TypeId__gr_Name varchar,
    PriorityId__gr_Name varchar,
    CtaId__gr_Name varchar,
    run_timestamp timestamp_ltz default current_timestamp()
);

create table if not exists {{ successplan_table }}
(
    RelationshipId varchar,
    DueDate varchar,
    ModifiedDate varchar,
    RelationshipId__gr_Name varchar,
    Gsid varchar,
    Name varchar,
    OwnerId__gr_Name varchar,
    CompanyId varchar,
    SuccessPlanTypeId varchar,
    StatusId__gr_Name varchar,
    SuccessPlanTypeId__gr_Name varchar,
    CompanyId__gr_Name varchar,
    EntityType varchar,
    OwnerId varchar,
    StatusId varchar,
    OwnerId__gr_Email varchar,
    run_timestamp timestamp_ltz default current_timestamp()

);