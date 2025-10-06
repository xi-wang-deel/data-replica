select 
a.profile_id,
p.name,
p.profile_type,
p.email,
p.kyc,
sum(
    case when tm_rule_id = 1 then 1
        when tm_rule_id = 2 then 2
        when tm_rule_id = 3 then 1 
        when tm_rule_id = 4 then 2
        when tm_rule_id = 5 then 1
        when tm_rule_id = 6 then 1
        when tm_rule_id = 7 then 1
        when tm_rule_id = 8 then 2
        when tm_rule_id = 9 then 2 
        when tm_rule_id = 10 then 2 
        when tm_rule_id = 11 then 2
        when tm_rule_id = 12 then 2
        when tm_rule_id = 13 then 2  -- Flag this event separately
        when tm_rule_id = 14 then 0.5 
        when tm_rule_id = 15 then 2
        when tm_rule_id = 16 then 1 
        when tm_rule_id = 17 then 2 
        when tm_rule_id = 18 then 3 
        when tm_rule_id = 19 then 4 
        when tm_rule_id = 20 then 4 
        when tm_rule_id = 21 then 4
        when tm_rule_id = 22 then 0.1
        when tm_rule_id = 23 then 1
        else 0 end
) as aml_score,
count(*) as triggers,
array_agg(distinct tm_rule_id) as tm_rules_triggered,
array_agg(tm_rule_id) as tm_rules_history
from aml.transaction_monitoring a 
left join rds.profile p on a.profile_id = p.id
group by 1,2,3,4,5
order by 6 desc, 1
