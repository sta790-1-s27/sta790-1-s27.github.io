-- Arrange the dated Markdown blocks in index.qmd into a weekday calendar.
local months = { 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec' }
local weekdays = { 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday' }

local function date(text)
  local year, month, day = text:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
  assert(year, 'Invalid calendar date: ' .. text .. ' (use YYYY-MM-DD)')
  local time = os.time({ year = tonumber(year), month = tonumber(month), day = tonumber(day), hour = 12 })
  assert(time and os.date('%Y-%m-%d', time) == text, 'Invalid calendar date: ' .. text)
  return time
end

local function monday(time)
  return time - ((os.date('*t', time).wday + 5) % 7) * 86400
end

local function html(blocks)
  return pandoc.write(pandoc.Pandoc(blocks), 'html')
end

function Div(calendar)
  if not calendar.classes:includes('course-calendar') then return end
  local first = date(assert(calendar.attributes.start, 'Calendar needs a start date'))
  local last = date(assert(calendar.attributes['end'], 'Calendar needs an end date'))
  assert(first <= last, 'Calendar start must precede its end')

  local events, caption = {}, ''
  for _, block in ipairs(calendar.content) do
    if block.t == 'Div' and block.classes:includes('calendar-caption') then
      caption = html(block.content)
    elseif block.t == 'Div' and block.attributes.date then
      local key = block.attributes.date
      local time = date(key)
      local weekday = os.date('*t', time).wday
      assert(time >= first and time <= last, 'Calendar entry outside course dates: ' .. key)
      assert(weekday >= 2 and weekday <= 6, 'Calendar entries must be on weekdays: ' .. key)
      block.attributes.date = nil
      events[key] = events[key] or {}
      table.insert(events[key], html({ block }))
    end
  end

  local output = { '<table class="course-calendar-table">',
    '<caption class="visually-hidden">' .. caption .. '</caption>',
    '<colgroup><col class="week-column"><col><col><col><col><col class="friday-column"></colgroup>',
    '<thead><tr><th scope="col" class="week-heading">Week</th>' }
  for i, day in ipairs(weekdays) do
    table.insert(output, '<th scope="col"' .. (i == 5 and ' class="class-day-heading"' or '') .. '>' .. day .. '</th>')
  end
  table.insert(output, '</tr></thead><tbody>')

  local week = 1
  for week_start = monday(first), monday(last), 7 * 86400 do
    table.insert(output, '<tr><th scope="row" class="week-number"><span class="visually-hidden">Week </span>'
      .. string.format('%02d', week) .. '</th>')
    for offset = 0, 4 do
      local time = week_start + offset * 86400
      local key = os.date('%Y-%m-%d', time)
      local day = os.date('*t', time)
      local classes = (time < first or time > last) and 'outside-course ' or ''
      if events[key] then classes = classes .. 'has-event' end
      table.insert(output, '<td class="' .. classes .. '"><time class="calendar-date" datetime="' .. key .. '">'
        .. '<span class="date-month">' .. months[day.month] .. '</span> ' .. day.day .. '</time>'
        .. table.concat(events[key] or {}) .. '</td>')
    end
    table.insert(output, '</tr>')
    week = week + 1
  end
  table.insert(output, '</tbody></table>')
  return pandoc.RawBlock('html', table.concat(output, '\n'))
end
