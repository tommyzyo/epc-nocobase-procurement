begin;

update collections
set options = (coalesce(options, '{}'::json)::jsonb || '{"filterTargetKey":"project_id"}'::jsonb)::json
where name in ('epcProjectDashboard', 'epcTaskCompletion');

update collections
set options = (coalesce(options, '{}'::json)::jsonb || '{"filterTargetKey":"package_id"}'::jsonb)::json
where name = 'epcPackageProgress';

update collections
set options = (coalesce(options, '{}'::json)::jsonb || '{"filterTargetKey":"user_id"}'::jsonb)::json
where name = 'epcUserWorkload';

commit;
