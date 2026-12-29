-- Populate the calendar and readings from data/schedule.yml (project metadata).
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

local schedule
local full_months = { 'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December' }

local function text(item, key)
  return pandoc.utils.stringify(assert(item[key], 'Schedule entry needs ' .. key))
end

local function link(item, key)
  return pandoc.Link({ pandoc.Str(text(item, key)) }, text(item, 'url'))
end

local function discussion_resources(meeting)
  local blocks = pandoc.Blocks({})
  if meeting.resources then
    blocks:insert(pandoc.Para({ pandoc.Strong({ pandoc.Str('Discussion resource:') }) }))
    local items = {}
    for _, resource in ipairs(meeting.resources) do
      table.insert(items, { pandoc.Plain({ link(resource, 'description') }) })
    end
    blocks:insert(pandoc.BulletList(items))
  end
  return blocks
end

local function meeting_blocks(meeting)
  local blocks = pandoc.Blocks({
    pandoc.Para({ pandoc.Strong({ pandoc.Str(text(meeting, 'theme')) }) })
  })
  local items = {}
  for _, reading in ipairs(meeting.readings) do
    table.insert(items, { pandoc.Plain({ link(reading, 'label'), pandoc.Space(),
      pandoc.Span({ pandoc.Str('Discussant: ' .. text(reading, 'discussant')) },
        pandoc.Attr('', { 'reading-discussant' })) }) })
  end
  blocks:insert(pandoc.BulletList(items))
  -- Calendar resources are paragraphs, matching the compact paper list above.
  for _, resource in ipairs(meeting.resources or {}) do
    blocks:insert(pandoc.Para({ link(resource, 'label') }))
  end
  return blocks
end

local function readings()
  local blocks = pandoc.Blocks({})
  for _, meeting in ipairs(schedule.meetings) do
    local key = text(meeting, 'date')
    local day = os.date('*t', date(key))
    blocks:insert(pandoc.Header(3, full_months[day.month] .. ' ' .. day.day .. ' — '
      .. text(meeting, 'theme'), pandoc.Attr('readings-' .. key)))
    local items = {}
    for _, reading in ipairs(meeting.readings) do
      table.insert(items, {
        pandoc.Para({ link(reading, 'citation') }),
        pandoc.Para({ pandoc.Strong({ pandoc.Str('Discussant:') }), pandoc.Space(),
          pandoc.Str(text(reading, 'discussant')) })
      })
    end
    blocks:insert(pandoc.OrderedList(items))
    blocks:extend(discussion_resources(meeting))
  end
  return blocks
end

local function populate(div)
  if div.classes:includes('reading-list') then
    div.content = readings()
    return div
  end
  if not div.classes:includes('course-calendar') then return end
  local first = date(text(schedule, 'start'))
  local last = date(text(schedule, 'end'))
  local events = {}
  local function add(item, blocks, classes)
    local key = text(item, 'date')
    events[key] = events[key] or {}
    table.insert(events[key], html({ pandoc.Div(blocks, pandoc.Attr('', classes)) }))
  end
  for _, meeting in ipairs(schedule.meetings) do
    add(meeting, meeting_blocks(meeting), { 'calendar-event' })
  end
  for _, deadline in ipairs(schedule.deadlines or {}) do
    add(deadline, {
      pandoc.Para({ pandoc.Strong({ pandoc.Str('Due') }) }),
      pandoc.Para({ link(deadline, 'label') }),
      pandoc.Para({ pandoc.Span({ pandoc.Str(text(deadline, 'time')) },
        pandoc.Attr('', { 'deadline-time' })) })
    }, { 'calendar-event', 'deadline-event' })
  end
  local caption = html({ pandoc.Para({ pandoc.Str(text(schedule, 'caption')) }) })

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
      local classes = (time < first or time > last) and 'outside-course' or ''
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

-- Load and validate metadata before walking the placeholder divs.
local function load(meta)
  schedule = assert(meta.schedule, 'Missing schedule metadata: check data/schedule.yml')
  local first, last = date(text(schedule, 'start')), date(text(schedule, 'end'))
  assert(first <= last, 'Calendar start must precede its end')
  local seen = {}
  for _, entries in ipairs({ schedule.meetings, schedule.deadlines or {} }) do
    for _, entry in ipairs(entries) do
      local key = text(entry, 'date')
      local time = date(key)
      assert(time >= first and time <= last, 'Calendar entry outside course dates: ' .. key)
      local weekday = os.date('*t', time).wday
      assert(weekday >= 2 and weekday <= 6, 'Calendar entries must be on weekdays: ' .. key)
      if entry.readings then
        assert(not seen[key], 'Duplicate class meeting: ' .. key)
        seen[key] = true
      end
    end
  end
end

return { { Meta = load }, { Div = populate } }
