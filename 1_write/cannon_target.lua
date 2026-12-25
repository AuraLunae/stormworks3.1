-- Cannon target （書くファイル その2）   決まりは「最初に読む.md」の ★2
-- 砲のレーダーが見ている船が、頼まれた船かどうかを確かめます。
-- 番号が 0 の時だけ「指定なし」。番号があるのに位置が 0, 0 の時は「見失った」で、
-- 別の船かもしれないので撃たせません。

function onTick()
  -- ▼ 受け取る値（変えないでください）
  local seenX      = input.getNumber(1)   -- 砲のレーダーがいま見ている標的 X (m)
  local seenY      = input.getNumber(2)   --                               Y (m)
  local seenHeight = input.getNumber(3)   --                               高さ (m)
  local wantedX    = input.getNumber(4)   -- 頼まれた標的 X （Target standard の出力5）
  local wantedY    = input.getNumber(5)   -- 頼まれた標的 Y （Target standard の出力6）
  local number     = input.getNumber(6)   -- 頼まれた標的の番号。0 = 指定なし

  -- ▼ ここに書く
  local mayFire = true
  if number ~= 0 then
    if wantedX == 0 and wantedY == 0 then
      -- 番号はあるが、頼まれた位置が 0, 0（見失った）: そのまま出し、撃てない
      mayFire = false
    else
      -- X, Y だけの直線距離（高さは使わない）
      local dx, dy = seenX - wantedX, seenY - wantedY
      if dx*dx + dy*dy > 150*150 then
        -- 150mより遠い: 別の船。頼まれた位置と高さ 0 を出し、撃てない
        seenX, seenY, seenHeight = wantedX, wantedY, 0
        mayFire = false
      end
    end
  end

  -- ▼ 出す値（毎ティック必ず出す）
  output.setNumber(1, seenX)        -- 砲が狙う X
  output.setNumber(2, seenY)        -- 砲が狙う Y
  output.setNumber(3, seenHeight)   -- 砲が狙う 高さ
  output.setBool(1, mayFire)        -- 撃ってよいか。false の間は、発射ボタンを押しても撃てない
end
