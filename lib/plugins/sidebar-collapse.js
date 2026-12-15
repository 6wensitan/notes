/*
 * 侧边栏目录折叠插件（自写，无外部依赖）
 * - 有子项的目录显示 ▶ 箭头，点击箭头或目录名展开 / 收起
 * - 默认收起；当前打开的文档所在目录自动展开
 * - 展开状态记在浏览器里，刷新后保持
 * - 不影响页面内标题目录（subMaxLevel 生成的 app-sub-sidebar）
 */
(function () {
  var KEY = 'notes-sidebar-collapse';

  function load() {
    try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; }
  }
  function save(s) {
    try { localStorage.setItem(KEY, JSON.stringify(s)); } catch (e) {}
  }
  var state = load();

  function directChild(li, test) {
    for (var i = 0; i < li.children.length; i++) {
      if (test(li.children[i])) return li.children[i];
    }
    return null;
  }
  function subList(li) {
    return directChild(li, function (c) {
      return c.tagName === 'UL' && !c.classList.contains('app-sub-sidebar');
    });
  }
  function labelEl(li) {
    return directChild(li, function (c) {
      return c.tagName === 'A' || c.classList.contains('sc-title');
    });
  }
  // 用「上级目录名/目录名」作为记忆状态的键
  function keyOf(li) {
    var parts = [];
    var n = li;
    while (n && n.tagName === 'LI') {
      var l = labelEl(n);
      parts.unshift(l ? l.textContent.trim() : '');
      n = n.parentElement ? n.parentElement.closest('li') : null;
    }
    return parts.join('/');
  }

  function setup(nav) {
    var items = nav.querySelectorAll('li');
    for (var i = 0; i < items.length; i++) {
      (function (li) {
        if (li.classList.contains('sc-folder')) return;
        var sub = subList(li);
        if (!sub) return;
        li.classList.add('sc-folder');

        var label = directChild(li, function (c) { return c.tagName === 'A'; });
        if (!label) {
          // 纯文字目录：把文字包进 span，方便点击
          label = document.createElement('span');
          label.className = 'sc-title';
          while (li.firstChild && li.firstChild !== sub) label.appendChild(li.firstChild);
          li.insertBefore(label, sub);
        }

        var caret = document.createElement('span');
        caret.className = 'sc-caret';
        caret.title = '展开 / 收起';
        label.insertBefore(caret, label.firstChild);

        function toggle(e) {
          e.preventDefault();
          e.stopPropagation();
          var open = !li.classList.contains('sc-open');
          li.classList.toggle('sc-open', open);
          state[keyOf(li)] = open;
          save(state);
        }
        caret.addEventListener('click', toggle);
        if (label.tagName !== 'A') label.addEventListener('click', toggle);
      })(items[i]);
    }
  }

  function apply(nav) {
    var folders = nav.querySelectorAll('li.sc-folder');
    for (var i = 0; i < folders.length; i++) {
      var li = folders[i];
      var k = keyOf(li);
      var open = state.hasOwnProperty(k) ? state[k] : false;
      // 当前文档所在的目录一定展开
      if (li.classList.contains('active') || li.querySelector('li.active')) open = true;
      li.classList.toggle('sc-open', open);
    }
  }

  function run() {
    var nav = document.querySelector('.sidebar-nav');
    if (!nav) return;
    setup(nav);
    apply(nav);
  }

  var css = [
    '.sidebar-nav li.sc-folder > ul:not(.app-sub-sidebar){display:none}',
    '.sidebar-nav li.sc-folder.sc-open > ul:not(.app-sub-sidebar){display:block}',
    '.sidebar-nav .sc-title{cursor:pointer;display:block;user-select:none}',
    '.sidebar-nav li.sc-folder > a{overflow:visible}',
    '.sidebar-nav .sc-title:hover{color:#42b983}',
    '.sidebar-nav .sc-caret{display:inline-block;width:12px;margin-left:-15px;margin-right:3px;',
    '  font-size:9px;color:#999;cursor:pointer;text-align:center;vertical-align:middle;',
    '  transition:transform .15s}',
    '.sidebar-nav .sc-caret::before{content:"\\25B6"}',
    '.sidebar-nav .sc-caret:hover{color:#42b983}',
    '.sidebar-nav li.sc-open > a > .sc-caret,',
    '.sidebar-nav li.sc-open > .sc-title > .sc-caret{transform:rotate(90deg)}'
  ].join('\n');
  var style = document.createElement('style');
  style.textContent = css;
  document.head.appendChild(style);

  window.$docsify = window.$docsify || {};
  window.$docsify.plugins = [].concat(function (hook) {
    hook.doneEach(run);
  }, window.$docsify.plugins || []);
})();
