-- for company table
create table company(
company_id int primary key auto_increment,
company_name varchar(100),
state varchar(50),
city varchar (50)
);

-- for Department table
create table Departments(
Department_id int primary key auto_increment,
Department_name varchar(50),
Department_head varchar(50),
company_id int,
foreign key (company_id) references company(company_id)
);

-- for Team table
create table Teams(
Team_id int primary key auto_increment,
Team_name varchar(50),
Team_lead varchar(50),
Department_id int,
foreign key (Department_id) references Departments(Department_id)
);

-- for Members table
create table Members(
Member_id int primary key auto_increment,
Member_name varchar(50),
role varchar(50),
Team_id int,
foreign key (Team_id) references Teams(Team_id)
);

-- import data 
-- load file 
SET @json = CAST(LOAD_FILE('C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/nested_data.json') AS CHAR);

-- inserting data into company
INSERT INTO company (company_name,state,city)
SELECT 
    JSON_UNQUOTE(JSON_EXTRACT(order_json, '$.company.name')) AS company_name,
    trim( substring_index( JSON_UNQUOTE(JSON_EXTRACT(order_json, '$.company.location')),',',1)) AS state,
    trim( substring_index( JSON_UNQUOTE(JSON_EXTRACT(order_json, '$.company.location')),',',-1)) AS city
FROM JSON_TABLE(@json, '$' COLUMNS (
    order_json JSON PATH '$'
)) AS jt;


-- inserting data into departments
insert into departments(Department_name,Department_head,company_id)
select 
	JSON_UNQUOTE(JSON_EXTRACT(order_json, '$.name')) as Department_name,
	JSON_UNQUOTE(JSON_EXTRACT(order_json, '$.head')) as Department_head,
	c.company_id 
FROM JSON_TABLE(@json, '$.company.departments[*]' COLUMNS (
    order_json JSON PATH '$'
)) AS jt 
join company c 
on c.company_name = JSON_UNQUOTE(JSON_EXTRACT(@json, '$.company.name'));


-- inserting data into Teams
insert into teams(Team_name,Team_lead,Department_id)
select 
	jt.team_name,
	jt.team_lead,
	d.Department_id
from json_table(@json, '$.company.departments[*]'
	columns (
		dept_name varchar(50) path '$.name',
		teams json path '$.teams[*]' )
	) as dept
join json_table(dept.teams, '$[*]'
	columns (
		team_name varchar(50) path '$.team_name',
		team_lead varchar(50) path '$.lead' )
	) as jt
join departments d 
	on d.Department_name = dept.dept_name;


-- insert into member table	
insert into members(Member_id,Member_name,role,Team_id)
select 
	jt.id,
	jt.name,
	jt.mrole,
	t.team_id
from json_table(@json, '$.company.departments[*]'
	columns (
		dept_name varchar(50) path '$.name',
		teams json path '$.teams[*]' )
	) as dept
join json_table(dept.teams, '$[*]'
	columns (
		team_name varchar(50) path '$.team_name',
		members json path '$.members[*]' )
	) as MT
join json_table(MT.members, '$[*]'
	columns (
		id varchar(50) path '$.id',
		name varchar(50) path '$.name',
		mrole varchar(50) path '$.role' )
	) as jt
join Teams t  
	on t.Team_name = MT.team_name;   

