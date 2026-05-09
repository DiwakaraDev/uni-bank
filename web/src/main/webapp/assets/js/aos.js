/**
 * AOS - Animate On Scroll Library
 * Version: 2.3.1
 * Local simplified copy for UniBank
 */
(function (global, factory) {
  if (typeof exports === 'object') {
    module.exports = factory();
  } else if (typeof define === 'function' && define.amd) {
    define(factory);
  } else {
    global.AOS = factory();
  }
})(this, function () {
  'use strict';

  var AOS = {};
  var options = {
    offset: 120,
    delay: 0,
    easing: 'ease',
    duration: 400,
    disable: false,
    once: false,
    mirror: false,
    anchorPlacement: 'top-bottom',
    startEvent: 'DOMContentLoaded',
    animatedClassName: 'aos-animate',
    initClassName: 'aos-init',
    useClassNames: false,
    disableMutationObserver: false,
    throttleDelay: 99,
    debounceDelay: 50
  };

  var $aosElements = [];
  var initialized = false;

  // Helper functions
  function extend(out) {
    out = out || {};
    for (var i = 1; i < arguments.length; i++) {
      if (arguments[i]) {
        for (var key in arguments[i]) {
          if (arguments[i].hasOwnProperty(key)) {
            out[key] = arguments[i][key];
          }
        }
      }
    }
    return out;
  }

  function throttle(func, limit) {
    var inThrottle;
    return function() {
      var args = arguments;
      var context = this;
      if (!inThrottle) {
        func.apply(context, args);
        inThrottle = true;
        setTimeout(function() {
          inThrottle = false;
        }, limit);
      }
    };
  }

  function debounce(func, wait, immediate) {
    var timeout;
    return function() {
      var context = this, args = arguments;
      var later = function() {
        timeout = null;
        if (!immediate) func.apply(context, args);
      };
      var callNow = immediate && !timeout;
      clearTimeout(timeout);
      timeout = setTimeout(later, wait);
      if (callNow) func.apply(context, args);
    };
  }

  // Get elements
  function getElements(selector) {
    if (selector && selector.length) {
      return Array.prototype.slice.call(selector);
    }
    return Array.prototype.slice.call(document.querySelectorAll('[data-aos]'));
  }

  // Check if element is in viewport
  function isInViewport(element) {
    var rect = element.getBoundingClientRect();
    var html = document.documentElement;
    return (
      rect.top >= 0 &&
      rect.left >= 0 &&
      rect.bottom <= (window.innerHeight || html.clientHeight) &&
      rect.right <= (window.innerWidth || html.clientWidth)
    );
  }

  // Check if should animate
  function shouldAnimate(element, top, bottom) {
    var offset = parseInt(element.getAttribute('data-aos-offset') || options.offset);
    var anchor = element.getAttribute('data-aos-anchor');
    var anchorElement = anchor ? document.querySelector(anchor) : element;
    
    if (!anchorElement) return false;

    var rect = anchorElement.getBoundingClientRect();
    var elementTop = rect.top + window.pageYOffset;
    var elementBottom = elementTop + rect.height;
    
    var viewportTop = window.pageYOffset;
    var viewportBottom = viewportTop + window.innerHeight;

    return elementTop - offset <= viewportBottom && 
           elementBottom + offset >= viewportTop;
  }

  // Apply animation
  function applyAOS(element, force) {
    var animatedClassName = options.animatedClassName;
    var duration = element.getAttribute('data-aos-duration') || options.duration;
    var delay = element.getAttribute('data-aos-delay') || options.delay;
    var easing = element.getAttribute('data-aos-easing') || options.easing;

    if (shouldAnimate(element)) {
      element.classList.add(animatedClassName);
    } else if (options.mirror || force) {
      element.classList.remove(animatedClassName);
    }
  }

  // Handle scroll
  function handleScroll() {
    $aosElements.forEach(function(element) {
      applyAOS(element);
    });
  }

  // Prepare elements
  function prepare(elements) {
    elements = elements || getElements();
    
    elements.forEach(function(element) {
      var duration = element.getAttribute('data-aos-duration') || options.duration;
      var delay = element.getAttribute('data-aos-delay') || options.delay;
      var easing = element.getAttribute('data-aos-easing') || options.easing;
      
      element.style.transitionDuration = duration + 'ms';
      element.style.transitionDelay = delay + 'ms';
      element.style.transitionTimingFunction = easing;
      
      element.classList.add(options.initClassName);
    });

    return elements;
  }

  // Initialize AOS
  function init(settings) {
    options = extend(options, settings);

    $aosElements = prepare();

    // Handle initial animation state
    handleScroll();

    // Add event listeners
    window.addEventListener('scroll', throttle(handleScroll, options.throttleDelay));
    window.addEventListener('resize', debounce(handleScroll, options.debounceDelay));

    initialized = true;
    return $aosElements;
  }

  // Refresh animations
  function refresh() {
    if (initialized) {
      $aosElements = prepare();
      handleScroll();
    }
  }

  // Public API
  AOS.init = init;
  AOS.refresh = refresh;
  AOS.refreshHard = function() {
    $aosElements.forEach(function(element) {
      element.classList.remove(options.animatedClassName, options.initClassName);
    });
    refresh();
  };

  return AOS;
});

// Auto-initialize when DOM is ready
if (typeof window !== 'undefined') {
  window.addEventListener('DOMContentLoaded', function() {
    if (window.AOS && typeof window.AOS.init === 'function') {
      // Don't auto-init, let the user call AOS.init()
    }
  });
}
