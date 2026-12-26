-- Sửa 5 tên khối kiến thức của CTĐT CNTT 2023 bị cắt ở "... theo chuyên ngành của"
-- trong cơ sở dữ liệu đã nạp trước khi data/curricula.json được sửa.
-- Chạy lại nhiều lần vẫn an toàn.
UPDATE app_curriculum_group
SET "groupName" = replace(
  "groupName",
  'theo chuyên ngành của',
  'theo chuyên ngành của mình)'
)
WHERE "groupName" LIKE '%(Sinh viên chọn 2 học phần theo chuyên ngành của%'
  AND "groupName" NOT LIKE '%của mình)%';
