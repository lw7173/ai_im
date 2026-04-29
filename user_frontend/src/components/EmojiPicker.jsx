import React, { useState } from 'react';
import './EmojiPicker.css';

const EmojiPicker = ({ onSelect, onClose }) => {
  const [activeTab, setActiveTab] = useState('emoji');

  // 常用emoji表情
  const emojis = [
    '😀', '😃', '😄', '😁', '😆', '😅', '🤣', '😂',
    '🙂', '🙃', '😉', '😊', '😇', '🥰', '😍', '🤩',
    '😘', '😗', '😚', '😙', '😋', '😛', '😜', '🤪',
    '😝', '🤑', '🤗', '🤭', '🤫', '🤔', '🤐', '🤨',
    '😐', '😑', '😶', '😏', '😒', '🙄', '😬', '🤥',
    '😌', '😔', '😪', '🤤', '😴', '😷', '🤒', '🤕',
    '🤢', '🤮', '🤧', '🥵', '🥶', '🥴', '😵', '🤯',
    '🤠', '🥳', '😎', '🤓', '🧐', '😕', '😟', '🙁',
    '☹️', '😮', '😯', '😲', '😳', '🥺', '😦', '😧',
    '😨', '😰', '😥', '😢', '😭', '😱', '😖', '😣',
    '😞', '😓', '😩', '😫', '🥱', '😤', '😡', '😠',
    '🤬', '😈', '👿', '💀', '☠️', '💩', '🤡', '👹',
    '👺', '👻', '👽', '👾', '🤖', '😺', '😸', '😹',
    '😻', '😼', '😽', '🙀', '😿', '😾', '👋', '🤚',
    '🖐', '✋', '🖖', '👌', '🤏', '✌️', '🤞', '🤟',
    '🤘', '🤙', '👈', '👉', '👆', '🖕', '👇', '☝️',
    '👍', '👎', '✊', '👊', '🤛', '🤜', '👏', '🙌',
    '👐', '🤲', '🤝', '🙏', '✍️', '💅', '🤳', '💪',
    '🦾', '🦿', '🦵', '🦶', '👂', '🦻', '👃', '🧠',
    '🦷', '🦴', '👀', '👁', '👅', '👄', '💋', '🩸',
    '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍',
    '🤎', '💔', '❣️', '💕', '💞', '💓', '💗', '💖',
    '💘', '💝', '💟', '☮️', '✝️', '☪️', '🕉', '☸️',
    '✡️', '🔯', '🕎', '☯️', '☦️', '🛐', '⛎', '♈',
    '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐',
    '♑', '♒', '♓', '🆔', '⚛️', '🉑', '☢️', '☣️',
    '📴', '📳', '🈶', '🈚', '🈸', '🈺', '🈷️', '✴️',
    '🆚', '💮', '🉐', '㊙️', '㊗️', '🈴', '🈵', '🈹',
    '🈲', '🅰️', '🅱️', '🆎', '🆑', '🅾️', '🆘', '❌',
    '⭕', '🛑', '⛔', '📛', '🚫', '💯', '💢', '♨️',
  ];

  // 图片表情包（可以扩展为从服务器加载）
  const imageEmojis = [
    { id: 1, url: 'https://em-content.zobj.net/thumbs/120/apple/354/thumbs-up_1f44d.png', name: '点赞' },
    { id: 2, url: 'https://em-content.zobj.net/thumbs/120/apple/354/clapping-hands_1f44f.png', name: '鼓掌' },
    { id: 3, url: 'https://em-content.zobj.net/thumbs/120/apple/354/folded-hands_1f64f.png', name: '祈祷' },
    { id: 4, url: 'https://em-content.zobj.net/thumbs/120/apple/354/fire_1f525.png', name: '火' },
    { id: 5, url: 'https://em-content.zobj.net/thumbs/120/apple/354/party-popper_1f389.png', name: '庆祝' },
    { id: 6, url: 'https://em-content.zobj.net/thumbs/120/apple/354/red-heart_2764-fe0f.png', name: '爱心' },
    { id: 7, url: 'https://em-content.zobj.net/thumbs/120/apple/354/rocket_1f680.png', name: '火箭' },
    { id: 8, url: 'https://em-content.zobj.net/thumbs/120/apple/354/star_2b50.png', name: '星星' },
  ];

  const handleEmojiClick = (emoji) => {
    onSelect(emoji, 'emoji');
  };

  const handleImageClick = (image) => {
    onSelect(image.url, 'image');
  };

  return (
    <div className="emoji-picker">
      <div className="emoji-picker-header">
        <div className="emoji-picker-tabs">
          <button
            className={`emoji-tab ${activeTab === 'emoji' ? 'emoji-tab-active' : ''}`}
            onClick={() => setActiveTab('emoji')}
          >
            😀 Emoji
          </button>
          <button
            className={`emoji-tab ${activeTab === 'image' ? 'emoji-tab-active' : ''}`}
            onClick={() => setActiveTab('image')}
          >
            🖼️ 表情包
          </button>
        </div>
        <button className="emoji-picker-close" onClick={onClose}>
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none">
            <path d="M18 6L6 18M6 6l12 12" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
          </svg>
        </button>
      </div>

      <div className="emoji-picker-content">
        {activeTab === 'emoji' && (
          <div className="emoji-grid">
            {emojis.map((emoji, index) => (
              <button
                key={index}
                className="emoji-item"
                onClick={() => handleEmojiClick(emoji)}
                title={emoji}
              >
                {emoji}
              </button>
            ))}
          </div>
        )}

        {activeTab === 'image' && (
          <div className="emoji-image-grid">
            {imageEmojis.map((image) => (
              <button
                key={image.id}
                className="emoji-image-item"
                onClick={() => handleImageClick(image)}
                title={image.name}
              >
                <img src={image.url} alt={image.name} />
              </button>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};

export default EmojiPicker;
