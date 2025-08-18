alter table raw.data_science.ai_sat_score 
add column 
    agent_final_score number(38,0) default null,
    agent_resolution_score number(38,0) default null,
    agent_resolution_reasoning varchar(16777216) default null,
    agent_resolution_suggestions varchar(16777216) default null,
    agent_operational_metrics_score number(38,0) default null,
    agent_operational_metrics_reasoning varchar(16777216) default null,
    agent_operational_metrics_suggestions varchar(16777216) default null;