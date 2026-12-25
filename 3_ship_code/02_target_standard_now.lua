-- common standard between the number keys and the launchers that take coordinates. As built it only passes on what the keys hold; the owner of the ship writes his own here.
-- numbers in: 1-24 six radar contacts a tick (X east, Y north, height, number + 1000 x mark), 25 target number of the cannon (0: none), 26 free, 27-28 Guillotine X Y, 29-30 fourth weapon X Y, 31-32 target number of Guillotine, of the fourth weapon (0: it holds coordinates)
-- on/off in: 17-21 Enter for missiles, guns, Guillotine, fourth weapon, cannon. numbers out: 1-2 Guillotine X Y, 3-4 fourth weapon X Y, 5-6 where the target of the cannon is, 0 0 without one (goes to the script "Cannon target")
function onTick() for i=1,4 do output.setNumber(i,input.getNumber(26+i)) end end
