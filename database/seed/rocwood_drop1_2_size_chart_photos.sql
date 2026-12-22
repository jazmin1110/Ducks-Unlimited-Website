-- Rocwood Drops 1 + 2: swap the old slim flat-lay photos for the
-- size-chart renders (Dec 22 2026). Model (on-body) photos stay as they are.
-- New files live in /public/images/products/rocwood-drop-1 and -drop-2.
-- Only rows whose URL ends in "-1-flat-front.jpg" or "-2-flat-back.jpg" change.
-- The old files are still in Supabase Storage, so this can be undone by
-- putting the old URLs back (the run on Dec 22 logged them).

with map(url_key, code) as (values
  -- url_key = part of the old file name, code = render code
  ('long-run-white',           'D1-RUN-LR'),
  ('running-club-white',       'D1-RUN-W'),
  ('running-club-snorkel-blue','D1-RUN-SB'),
  ('tennis-blue',              'D1-TEN-BL'),
  ('tennis-green',             'D1-TEN-GR'),
  ('tennis-clay',              'D1-TEN-CL'),
  ('same-time-tomorrow-cork',  'D2-ML-3'),
  ('mullets-turtle-dove',      'D2-MM-1T'),
  ('mullets-black',            'D2-MM-1B'),
  ('weekend-catch-white',      'D2-WC-1'),
  ('weekend-catch-black',      'D2-WC-2'),
  ('manila-post-card',         'D2-MNL-PC'),
  ('pearl-of-the-orient',      'D2-MNL-PO'),
  ('merienda-club',            'D2-MNL-SF')
),
new_urls as (
  select pi.id, pi.image_url as old_url,
    'https://ducks-unlimited-website.vercel.app/images/products/rocwood-drop-'
      || substr(m.code, 2, 1) || '/RW-' || m.code
      || case when p.name ilike '%oversized%' then '_oversized' else '_classic' end
      || case when pi.image_url like '%-1-flat-front.jpg' then '_front.jpg' else '_back.jpg' end
      as new_url
  from product_images pi
  join products p on p.id = pi.product_id
  join map m on pi.image_url like '%-' || m.url_key || '-%'
  where pi.image_url like '%-1-flat-front.jpg' or pi.image_url like '%-2-flat-back.jpg'
)
update product_images pi
set image_url = n.new_url
from new_urls n
where pi.id = n.id
returning pi.id, n.old_url, n.new_url;
