import re
import os

os.chdir(r"c:\Users\Kevin\.gemini\antigravity-ide\scratch\revolution")

with open('index.html', 'r', encoding='utf-8') as f:
    index_html = f.read()

style_match = re.search(r'<style>([\s\S]*?)</style>', index_html)
if style_match:
    style_content = style_match.group(1)
    with open('style.css', 'w', encoding='utf-8') as f:
        f.write(style_content)
    index_html = index_html[:style_match.start()] + '<link rel="stylesheet" href="style.css">' + index_html[style_match.end():]
    with open('index.html', 'w', encoding='utf-8') as f:
        f.write(index_html)
        print("Updated index.html and created style.css")

nav_match = re.search(r'(<div class="top-banner">[\s\S]*?</nav>)', index_html)
if nav_match:
    nav_content = nav_match.group(1)

    for filename in ['about.html', 'vision.html']:
        with open(filename, 'r', encoding='utf-8') as f:
            content = f.read()
        
        content = re.sub(r'<style>[\s\S]*?</style>', '<link rel="stylesheet" href="style.css">', content)
        content = re.sub(r'<div class="top-banner">[\s\S]*?</nav>', nav_content, content)
        
        with open(filename, 'w', encoding='utf-8') as f:
            f.write(content)
            print(f"Updated {filename}")
