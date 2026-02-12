#!/bin/bash

# <xbar.title>Time Left Today</xbar.title>
# <xbar.version>v2.0</xbar.version>
# <xbar.author>jackjack</xbar.author>
# <xbar.desc>Modern workday countdown with gradient progress and SF Symbols</xbar.desc>

# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>

START_HOUR=8
END_HOUR=17

NOW_EPOCH=$(date +%s)
CURRENT_HOUR=$(date +%-H)
CURRENT_MIN=$(date +%M)
TODAY=$(date +%Y-%m-%d)
START_EPOCH=$(date -j -f "%Y-%m-%d %H:%M:%S" "$TODAY 08:00:00" +%s)
END_EPOCH=$(date -j -f "%Y-%m-%d %H:%M:%S" "$TODAY 17:00:00" +%s)
TOTAL=$((END_EPOCH - START_EPOCH))

# Format time as 12h with AM/PM
format_time() {
  local h=$1
  if [ "$h" -gt 12 ]; then
    echo "$((h - 12)):00 PM"
  elif [ "$h" -eq 12 ]; then
    echo "12:00 PM"
  else
    echo "${h}:00 AM"
  fi
}

NOW_12H=$(date +"%-I:%M %p")

# Gradient progress bar using colored circle emojis (15 segments)
gradient_bar() {
  local pct=$1
  local width=15
  local filled=$(( (pct * width + 50) / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  local empty=$((width - filled))
  local bar=""

  for ((i=0; i<filled; i++)); do
    # color transitions: green → teal → blue → purple
    local seg_pct=$(( (i * 100) / width ))
    if [ "$seg_pct" -lt 25 ]; then
      bar+="🟢"
    elif [ "$seg_pct" -lt 50 ]; then
      bar+="🔵"
    elif [ "$seg_pct" -lt 75 ]; then
      bar+="🟣"
    else
      bar+="🟠"
    fi
  done
  for ((i=0; i<empty; i++)); do bar+="⚫"; done
  echo "$bar"
}

# Thin block bar for dropdown
block_bar() {
  local pct=$1
  local width=20
  local filled=$(( (pct * width + 50) / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  local empty=$((width - filled))
  local bar=""
  for ((i=0; i<filled; i++)); do bar+="▓"; done
  for ((i=0; i<empty; i++)); do bar+="░"; done
  echo "$bar"
}

if [ "$NOW_EPOCH" -lt "$START_EPOCH" ]; then
  MINS_UNTIL=$(( (START_EPOCH - NOW_EPOCH) / 60 ))
  HRS_UNTIL=$((MINS_UNTIL / 60))
  MINS_PART=$((MINS_UNTIL % 60))

  if [ "$HRS_UNTIL" -gt 0 ]; then
    TIME_STR="${HRS_UNTIL}h ${MINS_PART}m"
  else
    TIME_STR="${MINS_PART}m"
  fi

  echo "☀️ ${TIME_STR} | sfimage=sunrise.fill sfcolor=#F5A623,#FFD93D size=13"
  echo "---"
  echo "Good Morning | size=18 md=true color=#F5A623,#FFD93D"
  echo "Workday starts in ${TIME_STR} | size=12 color=#8E8E93,#98989D"
  echo "---"
  echo "Schedule | size=11 color=#8E8E93,#98989D"
  echo "$(format_time $START_HOUR) → $(format_time $END_HOUR) | sfimage=calendar size=13 color=#F5A623,#FFD93D"
  echo "---"
  echo "☕  Grab a coffee and ease in | size=13 color=#8E8E93,#98989D"
  echo "---"
  echo "$(block_bar 0)  0% | font=Menlo size=11 color=#3A3A3C,#636366"
  echo "---"
  echo "Refresh | refresh=true sfimage=arrow.triangle.2.circlepath color=#8E8E93,#98989D"

elif [ "$NOW_EPOCH" -gt "$END_EPOCH" ]; then
  echo "✅ Done | sfimage=checkmark.seal.fill sfcolor=#34C759,#30D158 size=13"
  echo "---"
  echo "Workday Complete | size=18 md=true color=#34C759,#30D158"
  echo "---"
  echo "$(block_bar 100)  100% | font=Menlo size=11 color=#34C759,#30D158"
  echo "---"
  echo "🎊  Great work today! | size=13"
  echo "🌙  Time to recharge | size=13 color=#8E8E93,#98989D"
  echo "---"
  echo "Refresh | refresh=true sfimage=arrow.triangle.2.circlepath color=#8E8E93,#98989D"

else
  ELAPSED=$((NOW_EPOCH - START_EPOCH))
  REMAINING=$((END_EPOCH - NOW_EPOCH))
  PCT=$(( (ELAPSED * 100) / TOTAL ))
  HOURS=$((REMAINING / 3600))
  MINS=$(( (REMAINING % 3600) / 60 ))
  ELAPSED_H=$((ELAPSED / 3600))
  ELAPSED_M=$(( (ELAPSED % 3600) / 60 ))

  # Menu bar: compact + modern
  if [ "$HOURS" -gt 0 ]; then
    TIME_DISPLAY="${HOURS}h${MINS}m"
  else
    TIME_DISPLAY="${MINS}m"
  fi

  echo "${TIME_DISPLAY} left | size=13"

  # Dropdown
  echo "---"
  echo "Progress | size=11 color=#8E8E93,#98989D"
  echo "$(block_bar $PCT) ${PCT}% | font=Menlo size=11 color=$MC"
  echo "---"
  echo "Time | size=11 color=#8E8E93,#98989D"
  echo "${HOURS}h ${MINS}m remaining | size=13 sfimage=hourglass.bottomhalf.filled sfcolor=$MC"
  echo "${ELAPSED_H}h ${ELAPSED_M}m elapsed | size=13 color=#8E8E93,#98989D"
  echo "---"
  echo "Schedule | size=11 color=#8E8E93,#98989D"
  echo "$(format_time $START_HOUR) → $(format_time $END_HOUR) | sfimage=calendar size=12 color=#8E8E93,#98989D"
  echo "Now: ${NOW_12H} | size=12 color=#8E8E93,#98989D"
  echo "---"
  echo "Refresh | refresh=true sfimage=arrow.triangle.2.circlepath color=#8E8E93,#98989D"
fi