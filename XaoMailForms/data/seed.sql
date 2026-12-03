CREATE TABLE topics (
    slug TEXT PRIMARY KEY NOT NULL,
    label TEXT NOT NULL,
    mailbox TEXT NOT NULL
);
INSERT INTO topics VALUES
    ('documentation', 'Documentation', 'docs@example.org'),
    ('project', 'Project enquiries', 'project@example.org');
