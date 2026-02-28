-- Create items table for demo
CREATE TABLE IF NOT EXISTS items (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Enable Row Level Security (RLS)
ALTER TABLE items ENABLE ROW LEVEL SECURITY;

-- Create policy to allow all operations for now (you can restrict this later)
CREATE POLICY "Allow all operations on items" ON items
  FOR ALL
  USING (true)
  WITH CHECK (true);

-- Insert some sample data
INSERT INTO items (name, description) VALUES
  ('Sample Item 1', 'This is a test item created from SQL'),
  ('Sample Item 2', 'Another example item'),
  ('Sample Item 3', 'Third item for testing');
