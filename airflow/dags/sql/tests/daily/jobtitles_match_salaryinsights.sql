/****************************************************************

@anthony
JobTitles.name exists which is not in SalaryInsights.jobtitle

SalaryInsights is the source for all JobTitles wage ranges and
hence suggestions should match. Check diff and update Jotitles
with dev if required.

****************************************************************/

with salary_jobtitles as (
    select distinct
        jobtitle
    from raw.deel_public.salaryinsights
)

select
    job.id,
    job.name,
    job.enabled
from 
    raw.deel_public.jobtitles job
    left join salary_jobtitles sj
        on job.name = sj.jobtitle
where
    job.enabled = true
    and sj.jobtitle is null
order by 1 desc
