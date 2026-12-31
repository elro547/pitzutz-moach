"""tools/sheet.py a,b,c : puts pictures from shots/ on one sheet"""
import sys
from PIL import Image
n=sys.argv[1].split(','); W=960; H=540
o=Image.new('RGB',(W*2,H*((len(n)+1)//2)))
for i,x in enumerate(n): o.paste(Image.open(f'shots/{x}.png').convert('RGB').resize((W,H)),((i%2)*W,(i//2)*H))
o.save('shots/sheet.jpg',quality=88)
