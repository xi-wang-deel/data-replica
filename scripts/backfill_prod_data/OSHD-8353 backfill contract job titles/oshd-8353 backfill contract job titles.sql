-- CHECK THE DATA
select oid, name, job_title_name, job_title_id, ws.id as ws_id, ws."JobTitleId", ws."jobTitleName"
from contract c
join "WorkStatements" ws on ws."ContractId" = c.id and ws.status = 'active'
where oid in ('8ngEqbEv', '87YjNqrv', 'NvN666bv', 'bnmwpyVv', 'N76AK31n', 'VvKOANlv', '8ngEWG2v', 'NvNpLZon', 'xzDOW8vL', '5n03L4zm', '4nPVOqWv', 'bnmdd5lz',
              'xzDb1q7L', 'bnmwRWMv', 'B7ReG8Dn', '8nbEbezd', 'PzpyDYln', 'NzZPLNQ7', 'PzpyMben', 'evAYORvm', 'VnBA3AVz', 'kvVjG38v', 'e7XjOpOz', '4nP5E4O7',
              '4nP64kvP', 'DzwBROvj', 'B7RBrL70', '87Yj3pBv', 'bnmd86Vz', 'PzpED6nR', 'NzZPPAJ7', 'enkEJBvW', 'RzWLm29n', 'Q72eBXEn', 'LnjpGYvo', 'Jv1xVk7x',
              'evA6x4zm', 'NzZb5YQz', 'O7GXrw3v', 'NvNNGwov', 'RzWpAjRn', '5z8RwaV7', '47oGra37', 'ovak4jZn', 'NzZbDWdz', 'avq4w9Q7', 'RzWpVRpn', -- 'DveR4lqz',
              'Dve6bQze', 'NvNppmon', 'RzWVy9vN', 'o7JNX5X7', 'RzWLj6yn', 'oz53G8M7', 'pvx3DEV7', '5z8ZYVb7', 'NvNNENLv', 'VnLKywBz', 'DzwJK8vj', 'Pn4mPN71',
              'DveBMVpz', '8ngEk8yv');

-- 1. INSERT MISSING job titles
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Algorithms Developer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'AOR QA');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Back-End Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Backend Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Director - Data Engineering');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Director of Curriculum and Course Demand Engineering');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Director of Demand Generation');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Director of Platform Engineering');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Frontend Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Full-Stack Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Fullstack Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Jr Front-End Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Junior Integrations Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Marketing Campaign Manager');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Parsing Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Primatives QA');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Senior DevOps Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Senior Integrations Engineer');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Senior Project Manager');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Tech Recruiter Lead');
insert into "JobTitles" (enabled, "isEorAllowed", name) values (true, true, 'Technical Support Analyst');


-- 2. UPDATE CONTRACTS
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = '47oGra37';
update contract set job_title_name = 'Algorithms Developer', job_title_id = (select id from "JobTitles" where name = 'Algorithms Developer' limit 1) where oid = '4nP5E4O7';
update contract set job_title_name = 'Back-End Engineer', job_title_id = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where oid = '4nP64kvP';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = '4nPVOqWv';
update contract set job_title_name = 'Full Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full Stack Engineer' limit 1) where oid = '5n03L4zm';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = '5z8RwaV7';
update contract set job_title_name = 'Back-End Engineer', job_title_id = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where oid = '5z8ZYVb7';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = '87Yj3pBv';
update contract set job_title_name = 'AOR QA', job_title_id = (select id from "JobTitles" where name = 'AOR QA' limit 1) where oid = '87YjNqrv';
update contract set job_title_name = 'Head of Product', job_title_id = (select id from "JobTitles" where name = 'Head of Product' limit 1) where oid = '8nbEbezd';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = '8ngEk8yv';
update contract set job_title_name = 'Director of Demand Generation', job_title_id = (select id from "JobTitles" where name = 'Director of Demand Generation' limit 1) where oid = '8ngEqbEv';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = '8ngEWG2v';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'avq4w9Q7';
update contract set job_title_name = 'Director - Data Engineering', job_title_id = (select id from "JobTitles" where name = 'Director - Data Engineering' limit 1) where oid = 'B7RBrL70';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = 'B7ReG8Dn';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'bnmd86Vz';
update contract set job_title_name = 'Technical Support Analyst', job_title_id = (select id from "JobTitles" where name = 'Technical Support Analyst' limit 1) where oid = 'bnmdd5lz';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = 'bnmwpyVv';
update contract set job_title_name = 'Technical Support Analyst', job_title_id = (select id from "JobTitles" where name = 'Technical Support Analyst' limit 1) where oid = 'bnmwRWMv';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'Dve6bQze';
update contract set job_title_name = 'Senior Integrations Engineer', job_title_id = (select id from "JobTitles" where name = 'Senior Integrations Engineer' limit 1) where oid = 'DveBMVpz';
update contract set job_title_name = 'Director of Curriculum and Course Demand Engineering', job_title_id = (select id from "JobTitles" where name = 'Director of Curriculum and Course Demand Engineering' limit 1) where oid = 'DzwBROvj';
update contract set job_title_name = 'Parsing Engineer', job_title_id = (select id from "JobTitles" where name = 'Parsing Engineer' limit 1) where oid = 'DzwJK8vj';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'e7XjOpOz';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'enkEJBvW';
update contract set job_title_name = 'Data Engineer', job_title_id = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where oid = 'evA6x4zm';
update contract set job_title_name = 'Data Engineer', job_title_id = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where oid = 'evAYORvm';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'Jv1xVk7x';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'kvVjG38v';
update contract set job_title_name = 'Senior Project Manager', job_title_id = (select id from "JobTitles" where name = 'Senior Project Manager' limit 1) where oid = 'LnjpGYvo';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = 'N76AK31n';
update contract set job_title_name = 'QA Engineer', job_title_id = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where oid = 'NvN666bv';
update contract set job_title_name = 'Back-end Engineer', job_title_id = (select id from "JobTitles" where name = 'Back-end Engineer' limit 1) where oid = 'NvNNENLv';
update contract set job_title_name = 'Product Designer', job_title_id = (select id from "JobTitles" where name = 'Product Designer' limit 1) where oid = 'NvNNGwov';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'NvNpLZon';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'NvNppmon';
update contract set job_title_name = 'Marketing Campaign Manager', job_title_id = (select id from "JobTitles" where name = 'Marketing Campaign Manager' limit 1) where oid = 'NzZb5YQz';
update contract set job_title_name = 'Tech Recruiter Lead', job_title_id = (select id from "JobTitles" where name = 'Tech Recruiter Lead' limit 1) where oid = 'NzZbDWdz';
update contract set job_title_name = 'Data Engineer', job_title_id = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where oid = 'NzZPLNQ7';
update contract set job_title_name = 'Back-End Engineer', job_title_id = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where oid = 'NzZPPAJ7';
update contract set job_title_name = 'Data Engineer', job_title_id = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where oid = 'O7GXrw3v';
update contract set job_title_name = 'Senior DevOps Engineer', job_title_id = (select id from "JobTitles" where name = 'Senior DevOps Engineer' limit 1) where oid = 'o7JNX5X7';
update contract set job_title_name = 'Frontend Engineer', job_title_id = (select id from "JobTitles" where name = 'Frontend Engineer' limit 1) where oid = 'ovak4jZn';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'oz53G8M7';
update contract set job_title_name = 'QA', job_title_id = (select id from "JobTitles" where name = 'QA' limit 1) where oid = 'Pn4mPN71';
update contract set job_title_name = 'Digital Marketing Manager', job_title_id = (select id from "JobTitles" where name = 'Digital Marketing Manager' limit 1) where oid = 'pvx3DEV7';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'PzpED6nR';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'PzpyDYln';
update contract set job_title_name = 'Junior Integrations Engineer', job_title_id = (select id from "JobTitles" where name = 'Junior Integrations Engineer' limit 1) where oid = 'PzpyMben';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'Q72eBXEn';
update contract set job_title_name = 'Jr Front-End Engineer', job_title_id = (select id from "JobTitles" where name = 'Jr Front-End Engineer' limit 1) where oid = 'RzWLj6yn';
update contract set job_title_name = 'Back-End Engineer', job_title_id = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where oid = 'RzWLm29n';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'RzWpAjRn';
update contract set job_title_name = 'Fullstack Engineer', job_title_id = (select id from "JobTitles" where name = 'Fullstack Engineer' limit 1) where oid = 'RzWpVRpn';
update contract set job_title_name = 'Full-Stack Engineer', job_title_id = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where oid = 'RzWVy9vN';
update contract set job_title_name = 'Primatives QA', job_title_id = (select id from "JobTitles" where name = 'Primatives QA' limit 1) where oid = 'VnBA3AVz';
update contract set job_title_name = 'Backend Engineer', job_title_id = (select id from "JobTitles" where name = 'Backend Engineer' limit 1) where oid = 'VnLKywBz';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'VvKOANlv';
update contract set job_title_name = 'Director of Platform Engineering', job_title_id = (select id from "JobTitles" where name = 'Director of Platform Engineering' limit 1) where oid = 'xzDb1q7L';
update contract set job_title_name = 'Advisor', job_title_id = (select id from "JobTitles" where name = 'Advisor' limit 1) where oid = 'xzDOW8vL';

-- 3. UPDATE WORK STATEMENTS
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 149087;
update "WorkStatements" set "jobTitleName" = 'Algorithms Developer', "JobTitleId" = (select id from "JobTitles" where name = 'Algorithms Developer' limit 1) where id = 238063;
update "WorkStatements" set "jobTitleName" = 'Back-End Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where id = 250394;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 318278;
update "WorkStatements" set "jobTitleName" = 'Full Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full Stack Engineer' limit 1) where id = 303904;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 317625;
update "WorkStatements" set "jobTitleName" = 'Back-End Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where id = 130311;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 308299;
update "WorkStatements" set "jobTitleName" = 'AOR QA', "JobTitleId" = (select id from "JobTitles" where name = 'AOR QA' limit 1) where id = 311199;
update "WorkStatements" set "jobTitleName" = 'Head of Product', "JobTitleId" = (select id from "JobTitles" where name = 'Head of Product' limit 1) where id = 25784;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 281604;
update "WorkStatements" set "jobTitleName" = 'Director of Demand Generation', "JobTitleId" = (select id from "JobTitles" where name = 'Director of Demand Generation' limit 1) where id = 246479;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 249611;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 241738;
update "WorkStatements" set "jobTitleName" = 'Director - Data Engineering', "JobTitleId" = (select id from "JobTitles" where name = 'Director - Data Engineering' limit 1) where id = 17304;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 250031;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 251600;
update "WorkStatements" set "jobTitleName" = 'Technical Support Analyst', "JobTitleId" = (select id from "JobTitles" where name = 'Technical Support Analyst' limit 1) where id = 183673;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 306002;
update "WorkStatements" set "jobTitleName" = 'Technical Support Analyst', "JobTitleId" = (select id from "JobTitles" where name = 'Technical Support Analyst' limit 1) where id = 295356;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 250396;
update "WorkStatements" set "jobTitleName" = 'Senior Integrations Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Senior Integrations Engineer' limit 1) where id = 274885;
update "WorkStatements" set "jobTitleName" = 'Director of Curriculum and Course Demand Engineering', "JobTitleId" = (select id from "JobTitles" where name = 'Director of Curriculum and Course Demand Engineering' limit 1) where id = 38851;
update "WorkStatements" set "jobTitleName" = 'Parsing Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Parsing Engineer' limit 1) where id = 255129;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 112291;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 58378;
update "WorkStatements" set "jobTitleName" = 'Data Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where id = 295572;
update "WorkStatements" set "jobTitleName" = 'Data Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where id = 39835;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 250397;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 274872;
update "WorkStatements" set "jobTitleName" = 'Senior Project Manager', "JobTitleId" = (select id from "JobTitles" where name = 'Senior Project Manager' limit 1) where id = 227554;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 225381;
update "WorkStatements" set "jobTitleName" = 'QA Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'QA Engineer' limit 1) where id = 288342;
update "WorkStatements" set "jobTitleName" = 'Back-end Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Back-end Engineer' limit 1) where id = 272130;
update "WorkStatements" set "jobTitleName" = 'Product Designer', "JobTitleId" = (select id from "JobTitles" where name = 'Product Designer' limit 1) where id = 249285;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 149912;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 93549;
update "WorkStatements" set "jobTitleName" = 'Marketing Campaign Manager', "JobTitleId" = (select id from "JobTitles" where name = 'Marketing Campaign Manager' limit 1) where id = 277453;
update "WorkStatements" set "jobTitleName" = 'Tech Recruiter Lead', "JobTitleId" = (select id from "JobTitles" where name = 'Tech Recruiter Lead' limit 1) where id = 238064;
update "WorkStatements" set "jobTitleName" = 'Data Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where id = 301418;
update "WorkStatements" set "jobTitleName" = 'Back-End Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where id = 289015;
update "WorkStatements" set "jobTitleName" = 'Data Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Data Engineer' limit 1) where id = 309361;
update "WorkStatements" set "jobTitleName" = 'Senior DevOps Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Senior DevOps Engineer' limit 1) where id = 307127;
update "WorkStatements" set "jobTitleName" = 'Frontend Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Frontend Engineer' limit 1) where id = 217464;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 160946;
update "WorkStatements" set "jobTitleName" = 'QA', "JobTitleId" = (select id from "JobTitles" where name = 'QA' limit 1) where id = 219476;
update "WorkStatements" set "jobTitleName" = 'Digital Marketing Manager', "JobTitleId" = (select id from "JobTitles" where name = 'Digital Marketing Manager' limit 1) where id = 290400;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 250395;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 191727;
update "WorkStatements" set "jobTitleName" = 'Junior Integrations Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Junior Integrations Engineer' limit 1) where id = 274887;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 118771;
update "WorkStatements" set "jobTitleName" = 'Jr Front-End Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Jr Front-End Engineer' limit 1) where id = 225860;
update "WorkStatements" set "jobTitleName" = 'Back-End Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Back-End Engineer' limit 1) where id = 276660;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 99970;
update "WorkStatements" set "jobTitleName" = 'Fullstack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Fullstack Engineer' limit 1) where id = 124900;
update "WorkStatements" set "jobTitleName" = 'Full-Stack Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Full-Stack Engineer' limit 1) where id = 35096;
update "WorkStatements" set "jobTitleName" = 'Primatives QA', "JobTitleId" = (select id from "JobTitles" where name = 'Primatives QA' limit 1) where id = 298525;
update "WorkStatements" set "jobTitleName" = 'Backend Engineer', "JobTitleId" = (select id from "JobTitles" where name = 'Backend Engineer' limit 1) where id = 267836;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 318286;
update "WorkStatements" set "jobTitleName" = 'Director of Platform Engineering', "JobTitleId" = (select id from "JobTitles" where name = 'Director of Platform Engineering' limit 1) where id = 250393;
update "WorkStatements" set "jobTitleName" = 'Advisor', "JobTitleId" = (select id from "JobTitles" where name = 'Advisor' limit 1) where id = 48870;

-- CHECK THE DATA AGAIN
select oid, name, job_title_name, job_title_id, ws.id as ws_id, ws."JobTitleId", ws."jobTitleName"
from contract c
join "WorkStatements" ws on ws."ContractId" = c.id and ws.status = 'active'
where oid in ('8ngEqbEv', '87YjNqrv', 'NvN666bv', 'bnmwpyVv', 'N76AK31n', 'VvKOANlv', '8ngEWG2v', 'NvNpLZon', 'xzDOW8vL', '5n03L4zm', '4nPVOqWv', 'bnmdd5lz',
              'xzDb1q7L', 'bnmwRWMv', 'B7ReG8Dn', '8nbEbezd', 'PzpyDYln', 'NzZPLNQ7', 'PzpyMben', 'evAYORvm', 'VnBA3AVz', 'kvVjG38v', 'e7XjOpOz', '4nP5E4O7',
              '4nP64kvP', 'DzwBROvj', 'B7RBrL70', '87Yj3pBv', 'bnmd86Vz', 'PzpED6nR', 'NzZPPAJ7', 'enkEJBvW', 'RzWLm29n', 'Q72eBXEn', 'LnjpGYvo', 'Jv1xVk7x',
              'evA6x4zm', 'NzZb5YQz', 'O7GXrw3v', 'NvNNGwov', 'RzWpAjRn', '5z8RwaV7', '47oGra37', 'ovak4jZn', 'NzZbDWdz', 'avq4w9Q7', 'RzWpVRpn', -- 'DveR4lqz',
              'Dve6bQze', 'NvNppmon', 'RzWVy9vN', 'o7JNX5X7', 'RzWLj6yn', 'oz53G8M7', 'pvx3DEV7', '5z8ZYVb7', 'NvNNENLv', 'VnLKywBz', 'DzwJK8vj', 'Pn4mPN71',
              'DveBMVpz', '8ngEk8yv')
order by job_title_id nulls first;