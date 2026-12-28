"""يبني كلمات شاشة الأطفال: assets/kids/words.json والصور في assets/kids/img.

الصور من مجموعة Fluent Emoji ثلاثية الأبعاد (Microsoft، رخصة MIT) عبر حزمة npm:
  npm pack @lobehub/fluent-emoji-3d   ثم فك الضغط
  python3 tool/kids/build_words.py <package/assets>
"""
import json, os, sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SIZE = 224

# الموضوع: (المعرّف، الاسم، لونه، صورته، للصغار؟، الكلمات)
# الكلمة: (en, ar, صورة، سؤال الصغار، جملة قصيرة، جملة أطول)
# الصورة «n:3» تعني ثلاث تفاحات تُرسم في التطبيق.
T = [
 ("animals", "الحيوانات", "#F2A33A", "🐱", True, [
  ("cat","قطة","🐱","Where is the cat?","This is a cat.","The cat is sleeping on my bed."),
  ("dog","كلب","🐶","Where is the dog?","This is a dog.","The dog is running in the garden."),
  ("rabbit","أرنب","🐰","Where is the rabbit?","This is a rabbit.","The rabbit has got long ears."),
  ("bird","عصفور","🐦","Where is the bird?","This is a bird.","A little bird is on the tree."),
  ("fish","سمكة","🐟","Where is the fish?","This is a fish.","The fish can swim very fast."),
  ("cow","بقرة","🐮","Where is the cow?","This is a cow.","The cow gives us milk."),
  ("horse","حصان","🐴","Where is the horse?","This is a horse.","I want to ride a horse."),
  ("lion","أسد","🦁","Where is the lion?","This is a lion.","The lion is big and strong."),
  ("elephant","فيل","🐘","Where is the elephant?","This is an elephant.","An elephant is bigger than a horse."),
  ("monkey","قرد","🐵","Where is the monkey?","This is a monkey.","The monkey likes bananas."),
 ]),
 ("colours", "الألوان", "#E4574C", "🌈", True, [
  ("red","أحمر","🔴","Where is red?","It is red.","My favourite colour is red."),
  ("blue","أزرق","🔵","Where is blue?","It is blue.","The sky is blue today."),
  ("yellow","أصفر","🟡","Where is yellow?","It is yellow.","The banana is yellow."),
  ("green","أخضر","🟢","Where is green?","It is green.","The tree is tall and green."),
  ("orange","برتقالي","🟠","Where is orange?","It is orange.","I have got an orange bag."),
  ("purple","بنفسجي","🟣","Where is purple?","It is purple.","She has got a purple dress."),
  ("brown","بني","🟤","Where is brown?","It is brown.","The horse is brown."),
  ("black","أسود","⚫","Where is black?","It is black.","My shoes are black."),
  ("white","أبيض","⚪","Where is white?","It is white.","The snow is white and cold."),
 ]),
 ("numbers", "الأعداد", "#4C7DE0", "n:3", False, [
  ("one","واحد","n:1","","One apple.","I have got one apple."),
  ("two","اثنان","n:2","","Two apples.","I have got two hands."),
  ("three","ثلاثة","n:3","","Three apples.","There are three apples on the table."),
  ("four","أربعة","n:4","","Four apples.","A cat has got four legs."),
  ("five","خمسة","n:5","","Five apples.","I can count to five."),
  ("six","ستة","n:6","","Six apples.","There are six eggs in the box."),
  ("seven","سبعة","n:7","","Seven apples.","There are seven days in a week."),
  ("eight","ثمانية","n:8","","Eight apples.","My sister is eight."),
  ("nine","تسعة","n:9","","Nine apples.","The shop opens at nine."),
  ("ten","عشرة","n:10","","Ten apples.","I can count to ten in English."),
 ]),
 ("family", "العائلة", "#D9558A", "👪", True, [
  ("mum","أمي","🧕","Where is mum?","This is my mum.","My mum reads me a story."),
  ("dad","أبي","🧔","Where is dad?","This is my dad.","My dad plays football with me."),
  ("baby","طفل صغير","👶","Where is the baby?","This is a baby.","The baby is sleeping now."),
  ("grandma","جدتي","👵","Where is grandma?","This is my grandma.","My grandma makes good bread."),
  ("grandpa","جدي","👴","Where is grandpa?","This is my grandpa.","My grandpa tells funny stories."),
  ("sister","أختي","👧","Where is the sister?","This is my sister.","My sister likes drawing."),
  ("brother","أخي","👦","Where is the brother?","This is my brother.","My brother is older than me."),
 ]),
 ("food", "الطعام", "#5BA547", "🍎", True, [
  ("apple","تفاحة","🍎","Where is the apple?","I like apples.","I eat an apple every day."),
  ("banana","موزة","🍌","Where is the banana?","I like bananas.","This banana is very sweet."),
  ("bread","خبز","🍞","Where is the bread?","I like bread.","We eat bread for breakfast."),
  ("milk","حليب","🥛","Where is the milk?","I like milk.","I drink milk in the morning."),
  ("egg","بيضة","🥚","Where is the egg?","I like eggs.","I want an egg, please."),
  ("orange","برتقالة","🍊","Where is the orange?","I like oranges.","Can I have an orange, please?"),
  ("cheese","جبن","🧀","Where is the cheese?","I like cheese.","I want some bread and cheese."),
  ("rice","أرز","🍚","Where is the rice?","I like rice.","We have rice for lunch."),
  ("tomato","بندورة","🍅","Where is the tomato?","I like tomatoes.","There is a tomato in the salad."),
  ("grapes","عنب","🍇","Where are the grapes?","I like grapes.","These grapes are small and sweet."),
 ]),
 ("body", "جسمي", "#E88B5A", "✋", True, [
  ("eyes","عينان","👀","Where are the eyes?","I have two eyes.","I can see with my eyes."),
  ("nose","أنف","👃","Where is the nose?","This is my nose.","I can smell with my nose."),
  ("ear","أذن","👂","Where is the ear?","This is my ear.","I can hear with my ears."),
  ("mouth","فم","👄","Where is the mouth?","This is my mouth.","Open your mouth, please."),
  ("hand","يد","✋","Where is the hand?","This is my hand.","Wash your hands before you eat."),
  ("foot","قدم","🦶","Where is the foot?","This is my foot.","I kick the ball with my foot."),
  ("leg","ساق","🦵","Where is the leg?","This is my leg.","My leg hurts a little."),
  ("tooth","سن","🦷","Where is the tooth?","This is my tooth.","I brush my teeth every night."),
 ]),
 ("clothes", "الملابس", "#7A6BD1", "👕", False, [
  ("shirt","قميص","👕","","This is my shirt.","I am wearing a new shirt."),
  ("trousers","بنطال","👖","","These are my trousers.","My trousers are too long."),
  ("dress","فستان","👗","","This is my dress.","She is wearing a pretty dress."),
  ("shoe","حذاء","👟","","This is my shoe.","I can't find my other shoe."),
  ("socks","جوارب","🧦","","These are my socks.","My socks are warm."),
  ("coat","معطف","🧥","","This is my coat.","It is cold, so wear your coat."),
  ("hat","قبعة","👒","","This is my hat.","Wear a hat in the sun."),
  ("scarf","وشاح","🧣","","This is my scarf.","Grandma made this scarf for me."),
  ("gloves","قفازات","🧤","","These are my gloves.","I wear gloves in the winter."),
 ]),
 ("home", "البيت", "#2E9E8F", "🏠", False, [
  ("house","بيت","🏠","","This is a house.","Our house is near the school."),
  ("door","باب","🚪","","This is a door.","Please close the door."),
  ("window","نافذة","🪟","","This is a window.","Can you open the window?"),
  ("bed","سرير","🛏️","","This is a bed.","I go to bed at nine."),
  ("chair","كرسي","🪑","","This is a chair.","Sit on the chair, please."),
  ("key","مفتاح","🔑","","This is a key.","The key is under the chair."),
  ("cup","كوب","☕","","This is a cup.","The cup is on the table."),
  ("spoon","ملعقة","🥄","","This is a spoon.","I eat my rice with a spoon."),
  ("soap","صابون","🧼","","This is soap.","Wash your hands with soap."),
  ("phone","هاتف","📱","","This is a phone.","Dad is talking on the phone."),
 ]),
 ("school", "المدرسة", "#3E8FC9", "🎒", False, [
  ("book","كتاب","📕","","This is a book.","Open your book, please."),
  ("pencil","قلم رصاص","✏️","","This is a pencil.","Can I use your pencil?"),
  ("bag","حقيبة","🎒","","This is a bag.","My bag is very heavy."),
  ("ruler","مسطرة","📏","","This is a ruler.","I draw a line with a ruler."),
  ("scissors","مقص","✂️","","These are scissors.","Be careful with the scissors."),
  ("paper","ورقة","📄","","This is paper.","Write your name on the paper."),
  ("teacher","معلمة","👩‍🏫","","This is my teacher.","My teacher is kind and funny."),
  ("computer","حاسوب","💻","","This is a computer.","We learn English on the computer."),
  ("bell","جرس","🔔","","This is a bell.","The bell rings at eight."),
 ]),
 ("toys", "الألعاب", "#C9569F", "🧸", True, [
  ("ball","كرة","⚽","Where is the ball?","This is a ball.","Throw the ball to me!"),
  ("teddy","دب لعبة","🧸","Where is the teddy?","This is a teddy.","My teddy sleeps next to me."),
  ("kite","طائرة ورقية","🪁","Where is the kite?","This is a kite.","My kite is flying very high."),
  ("bike","دراجة","🚲","Where is the bike?","This is a bike.","I ride my bike after school."),
  ("drum","طبلة","🥁","Where is the drum?","This is a drum.","My brother is playing the drum."),
  ("robot","رجل آلي","🤖","Where is the robot?","This is a robot.","The robot can walk and talk."),
  ("puzzle","أحجية","🧩","Where is the puzzle?","This is a puzzle.","This puzzle is very difficult."),
  ("balloon","بالون","🎈","Where is the balloon?","This is a balloon.","I want the red balloon."),
 ]),
 ("transport", "المواصلات", "#D98A1F", "🚗", True, [
  ("car","سيارة","🚗","Where is the car?","This is a car.","Our car is old, but it is good."),
  ("bus","حافلة","🚌","Where is the bus?","This is a bus.","We go to school by bus."),
  ("train","قطار","🚂","Where is the train?","This is a train.","The train is very long."),
  ("boat","قارب","⛵","Where is the boat?","This is a boat.","The boat is on the sea."),
  ("tractor","جرار","🚜","Where is the tractor?","This is a tractor.","The farmer is driving a tractor."),
  ("taxi","سيارة أجرة","🚕","Where is the taxi?","This is a taxi.","We can take a taxi home."),
  ("truck","شاحنة","🚚","Where is the truck?","This is a truck.","The truck carries fruit to the shop."),
 ]),
 ("nature", "الطبيعة", "#3FA66B", "☀️", True, [
  ("sun","شمس","☀️","Where is the sun?","This is the sun.","The sun is hot today."),
  ("moon","قمر","🌙","Where is the moon?","This is the moon.","I can see the moon at night."),
  ("star","نجمة","⭐","Where is the star?","This is a star.","There are many stars in the sky."),
  ("tree","شجرة","🌳","Where is the tree?","This is a tree.","We sit under the big tree."),
  ("flower","زهرة","🌸","Where is the flower?","This is a flower.","I have a flower for my mum."),
  ("rain","مطر","🌧️","Where is the rain?","I like the rain.","Take your coat. It is going to rain."),
  ("sea","بحر","🌊","Where is the sea?","I like the sea.","We swim in the sea in summer."),
  ("snow","ثلج","❄️","Where is the snow?","I like snow.","The snow is very cold."),
 ]),
 ("feelings", "المشاعر", "#E0B020", "😊", False, [
  ("happy","سعيد","😊","","I am happy.","I am happy because I am with my friends."),
  ("sad","حزين","😢","","I am sad.","She is sad because she lost her toy."),
  ("angry","غاضب","😠","","I am angry.","Don't be angry with me."),
  ("tired","تعبان","🥱","","I am tired.","I am tired and I want to sleep."),
  ("scared","خائف","😨","","I am scared.","Don't be scared. I am here."),
  ("sick","مريض","🤒","","I am sick.","He is sick, so he is at home."),
  ("hot","حرّان","🥵","","I am hot.","I am hot. Can I have some water?"),
  ("cold","بردان","🥶","","I am cold.","I am cold. Where is my coat?"),
 ]),
 ("actions", "الأفعال", "#5B6CD9", "🏃", False, [
  ("run","يركض","🏃","","I can run.","I can run faster than you."),
  ("walk","يمشي","🚶","","I can walk.","We walk to school every day."),
  ("swim","يسبح","🏊","","I can swim.","My dad can swim very well."),
  ("sleep","ينام","😴","","I sleep at night.","I sleep eight hours every night."),
  ("write","يكتب","✍️","","I can write.","I can write my name in English."),
  ("clap","يصفّق","👏","","I can clap.","Clap your hands and sing with me."),
  ("cook","يطبخ","🧑‍🍳","","I can cook.","My mum and I cook on Friday."),
  ("laugh","يضحك","😂","","I laugh a lot.","My friends make me laugh."),
 ]),
]

PRAISE = ["Good job!", "Well done!", "Great!", "Yes, that's right!"]
HELPERS = {"again": "Let's try again.", "done": "You did it! See you soon."}
EXTRA_IMG = {"trophy": "🏆", "party": "🎉", "star": "⭐"}

def find(src, emoji):
    cps = [f"{ord(c):x}" for c in emoji]
    for v in ("-".join(cps), "-".join(c for c in cps if c != "fe0f"), "-".join(cps) + "-fe0f"):
        p = os.path.join(src, v + ".webp")
        if os.path.exists(p): return p
    raise SystemExit(f"لا صورة لـ {emoji} {cps}")

def main(src):
    img = os.path.join(ROOT, "assets/kids/img"); os.makedirs(img, exist_ok=True)
    for f in os.listdir(img): os.remove(os.path.join(img, f))
    def pic(emoji, name):
        if emoji.startswith("n:"): return emoji
        im = Image.open(find(src, emoji)).convert("RGBA")
        im.thumbnail((SIZE, SIZE), Image.LANCZOS)
        im.save(os.path.join(img, name + ".webp"), quality=86, method=6)
        return name
    themes = []
    for tid, ar, colour, cover, little, words in T:
        ens = [w[0] for w in words]; assert len(set(ens)) == len(ens), tid
        ws = []
        for en, war, em, q, s, l in words:
            assert not little or q, en
            ws.append({"id": f"{tid}.{en}", "en": en, "ar": war, "img": pic(em, f"{tid}_{en}"),
                       **({"q": q} if q else {}), "short": s, "long": l})
        themes.append({"id": tid, "ar": ar, "colour": colour, "img": pic(cover, f"theme_{tid}"), "little": little, "words": ws})
    for k, e in EXTRA_IMG.items(): pic(e, k)
    json.dump({"praise": PRAISE, **HELPERS, "themes": themes},
              open(os.path.join(ROOT, "assets/kids/words.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(len(themes), "themes", sum(len(t["words"]) for t in themes), "words", sum(1 for t in themes if t["little"]), "for little ones")

main(sys.argv[1])
