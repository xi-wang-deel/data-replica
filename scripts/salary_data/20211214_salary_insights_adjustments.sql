-- 1. Enable Software Developer on suggestions list
update "JobTitles" set enabled = true where id = 114;

-- 2. Unify job title with fuzzy job title
update "SalaryInsights" set "jobTitle" = 'Management' where "jobTitleFuzzy" = 'management';
update "SalaryInsights" set "jobTitle" = 'Software Developer' where "jobTitleFuzzy" = 'softwaredeve';

-- 3. Remove 120 duplicates
delete from "SalaryInsights" where "jobTitle" = 'Product Designer' and "jobTitleFuzzy" = 'productdesig';