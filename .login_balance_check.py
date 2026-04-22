from pathlib import Path
path = Path(r'C:\Users\HP\AndroidStudioProjects\remote_icu_monitor\lib\screens\login_screen.dart')
text = path.read_text()
lines = text.splitlines()
bal = 0
maxbal = 0
maxline = 0
for i, l in enumerate(lines, 1):
    delta = l.count('(') - l.count(')')
    bal += delta
    if bal > maxbal:
        maxbal = bal
        maxline = i
    if delta != 0:
        print(i, delta, l)
print('final', bal)
print('max', maxbal, maxline, lines[maxline-1])
