-- Target standard （書くファイル その1）   決まりは「最初に読む.md」の ★1
-- 番号を見るのは「決定した時」だけ。その後は、覚えている位置から150m以内で
-- いちばん近い組を、番号ではなく位置で追い続けます。
-- 番号は、船が一瞬消えると付け替わるので、番号を持ち越しません。

-- 兵装ごとの追跡状態: 位置 / 置き換えてからのティック数 / 位置を持っているか / 忘れたか / 取り込み窓
local T = {
  g = {x=0, y=0, age=0, set=false, forgot=false, win=0},
  m = {x=0, y=0, age=0, set=false, forgot=false, win=0},
  c = {x=0, y=0, age=0, set=false, forgot=false, win=0},
}
local MEM = {}    -- 番号ごとに、最後に見た X, Y と見たティック
local tick = 0

-- 1つの兵装を処理して、出すべき X, Y を返す（座標入力を使う兵装は nil を返す）
local function follow(w, number, enter, list)
  local s = T[w]
  -- A. 番号が 0 の時: 覚えていた船の位置を忘れる
  if number == 0 then
    s.set, s.forgot, s.age = false, false, 0
    return nil
  end
  -- 決定ボタンがオンの間と、オフになってから10ティックの間
  -- （オフのティックを1ティック目として、10ティック続ける）
  if enter then s.win = 11 else s.win = s.win - 1 end
  if s.win < 0 then s.win = 0 end
  if s.win > 0 then
    -- B.1 その番号の X, Y を取り込む（見つからなければ位置は「なし」）
    local px, py
    for i = 1, #list do
      if list[i][3] == number then px, py = list[i][1], list[i][2] break end
    end
    if not px then
      local m = MEM[number]
      if m and tick - m[3] <= 60 then px, py = m[1], m[2] end
    end
    if px then
      s.x, s.y, s.age, s.set, s.forgot = px, py, 0, true, false
    else
      s.set, s.forgot, s.age = false, false, 0
    end
  elseif s.set and not s.forgot then
    -- B.2 それ以外: 150m以下でいちばん近い組を探す（番号は見ない）
    local best, bx, by = 150*150, nil, nil
    for i = 1, #list do
      local dx, dy = list[i][1] - s.x, list[i][2] - s.y
      local d2 = dx*dx + dy*dy
      if d2 <= best then best, bx, by = d2, list[i][1], list[i][2] end
    end
    if bx then s.x, s.y, s.age = bx, by, 0 else s.age = s.age + 1 end
    -- 600ティックより長い: 位置を忘れる
    if s.age > 600 then s.set, s.forgot, s.age = false, true, 0 end
  end
  -- B.3 出すもの
  if s.set and not s.forgot and s.age <= 180 then return s.x, s.y end
  return 0, 0
end

function onTick()
  -- ▼ 受け取る値（変えないでください）
  -- 標的一覧: 1ティックに6組。k = 1〜6 の組は、チャンネル 4*k-3 〜 4*k
  --   x      = input.getNumber(4*k-3)          東 (m)
  --   y      = input.getNumber(4*k-2)          北 (m)
  --   height = input.getNumber(4*k-1)          高さ (m)
  --   number = input.getNumber(4*k) % 1000     標的の番号。0 ならその組は空
  local cannonNumber     = input.getNumber(25)   -- 砲の標的番号           0 = 指定なし
  local guillotineX      = input.getNumber(27)   -- Guillotine の座標      番号を打った時は 0
  local guillotineY      = input.getNumber(28)
  local mk41X            = input.getNumber(29)   -- MK41 の座標            番号を打った時は 0
  local mk41Y            = input.getNumber(30)
  local guillotineNumber = input.getNumber(31)   -- Guillotine の標的番号  0 = 番号ではなく座標
  local mk41Number       = input.getNumber(32)   -- MK41 の標的番号        0 = 番号ではなく座標
  local guillotineEnter  = input.getBool(19)     -- 決定ボタン。押している間だけ true
  local mk41Enter        = input.getBool(20)
  local cannonEnter      = input.getBool(21)

  -- ▼ ここに書く
  tick = tick + 1
  -- 準備: 番号ごとに、最後に見た X, Y を覚える（番号0の組は空なので無視）
  local list = {}
  for k = 1, 6 do
    local x, y = input.getNumber(4*k-3), input.getNumber(4*k-2)
    local n = input.getNumber(4*k) % 1000
    if n > 0 then
      list[#list+1] = {x, y, n}
      MEM[n] = {x, y, tick}
    end
  end
  -- Guillotine、MK41、砲を、それぞれ別々に、同じ決まりで処理する
  local gx, gy = follow("g", guillotineNumber, guillotineEnter, list)
  if gx then guillotineX, guillotineY = gx, gy end
  local mx, my = follow("m", mk41Number, mk41Enter, list)
  if mx then mk41X, mk41Y = mx, my end
  local cx, cy = follow("c", cannonNumber, cannonEnter, list)
  if not cx then cx, cy = 0, 0 end

  -- ▼ 出す値（毎ティック、6つとも必ず出す）
  output.setNumber(1, guillotineX)   -- Guillotine へ X
  output.setNumber(2, guillotineY)   -- Guillotine へ Y
  output.setNumber(3, mk41X)         -- MK41 へ X
  output.setNumber(4, mk41Y)         -- MK41 へ Y
  output.setNumber(5, cx)            -- 砲の標的 X （Cannon target へ）
  output.setNumber(6, cy)            -- 砲の標的 Y
end
